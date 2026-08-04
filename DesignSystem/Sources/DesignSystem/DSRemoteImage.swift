//
//  DSRemoteImage.swift
//  DesignSystem
//
//  Created by Ramazan Nazaev on 04.08.2026.
//

import SwiftUI
import UIKit

public final class ImageCache: @unchecked Sendable {
    public static let shared = ImageCache()

    private let cache = NSCache<NSString, UIImage>()
    private let coordinator = LoadCoordinator()

    private init() {
        cache.countLimit = 300
    }

    /// Синхронный доступ — если картинка уже в памяти, вернётся сразу, без ожидания
    public func cachedImage(for url: URL) -> UIImage? {
        cache.object(forKey: url.absoluteString as NSString)
    }

    public func image(for url: URL) async -> UIImage? {
        if let cached = cachedImage(for: url) {
            return cached
        }
        let image = await coordinator.load(url)
        if let image {
            cache.setObject(image, forKey: url.absoluteString as NSString)
        }
        return image
    }
}

/// Следит, чтобы на один URL шёл ровно один сетевой запрос,
/// даже если картинку одновременно запросили несколько вью
private actor LoadCoordinator {
    private var tasks: [URL: Task<UIImage?, Never>] = [:]

    func load(_ url: URL) async -> UIImage? {
        if let existing = tasks[url] {
            return await existing.value
        }

        let task = Task<UIImage?, Never> {
            guard let (data, _) = try? await URLSession.shared.data(from: url) else {
                return nil
            }
            return UIImage(data: data)
        }
        tasks[url] = task

        let image = await task.value
        tasks[url] = nil
        return image
    }
}

public struct DSRemoteImage<Placeholder: View>: View {
    private let url: URL?
    private let placeholder: Placeholder
    @State private var image: UIImage?

    public init(url: URL?, @ViewBuilder placeholder: () -> Placeholder) {
        self.url = url
        self.placeholder = placeholder()
        _image = State(initialValue: url.flatMap { ImageCache.shared.cachedImage(for: $0) })
    }

    public var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                placeholder
            }
        }
        .task(id: url) {
            guard let url, image == nil else { return }
            image = await ImageCache.shared.image(for: url)
        }
    }
}
