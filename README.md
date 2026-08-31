# WB DarkStore

iOS-приложение витрины доставки на **SwiftUI** — от каталога товаров до оформления заказа, с реальной интеграцией REST API. Учебный проект.

## Возможности

- **Каталог** — категории, товары, поиск с живой фильтрацией
- **Избранное** — синхронизация с сервером
- **Отзывы** — просмотр и добавление к товару
- **Корзина** — синхронизация с API, локальный офлайн-кэш (SwiftData), мгновенное восстановление состояния при запуске
- **Адреса доставки** — полный CRUD, геокодирование адреса в координаты
- **Оформление заказа** — выбор адреса и способа оплаты, экран успешного оформления
- **Профиль пользователя** — просмотр/редактирование, выход, удаление аккаунта
- **История и детали заказов** — состав, сумма, ETA, статус
- **Авторизация** — токен хранится в Keychain

## Стек

- **Swift**, **SwiftUI**, **Observation** (`@Observable`)
- **Swift Concurrency** — `async/await`, `actor` (потокобезопасный слой корзины, конкурентная загрузка изображений)
- **[swift-openapi-generator](https://github.com/apple/swift-openapi-generator)** — типобезопасный сетевой клиент и модели, сгенерированные прямо из OpenAPI-спеки
- **SwiftData** — локальное кэширование корзины
- **CoreLocation** — геокодирование адресов
- **Keychain** — хранение токена авторизации

## Архитектура

- Сервис-ориентированная архитектура: каждый домен (`CartService`, `ProductsService`, `AddressesService`, `OrdersService`, `UserService`, `FavouritesService`, ...) — отдельный `@Observable`-класс
- **Dependency Injection** через `ServiceLocator` — единый подход к внедрению зависимостей по всему приложению
- Корзина вынесена в `actor CartStore` (чистый сетевой/потокобезопасный слой) + тонкая `@Observable`-обёртка `CartService` для UI
- Единый механизм обработки ошибок API (`AlertService`) и индикаторов загрузки
- UI-компоненты вынесены в отдельный локальный Swift Package — **DesignSystem**

## Структура проекта
WB DarkStore/
├── Models/ — доменные модели (Product, Cart, Order, Address, ...)
├── Services/ — бизнес-логика, работа с API, DI (ServiceLocator)
├── Views/ — экраны на SwiftUI
├── openapi.yaml — спецификация бэкенда
DesignSystem/
└── Sources/DesignSystem/ — переиспользуемые UI-компоненты (DSButton, DSTextField, DSColors, ...)


## Требования

- Xcode 26+ (Swift 6)
- iOS 17+

## Запуск

1. Склонировать репозиторий
2. Создать `WB DarkStore/Config.xcconfig` (файл в `.gitignore`, в репозитории его нет) со своим токеном: API_TOKEN = <ваш токен>
3. Открыть `WB DarkStore.xcodeproj` в Xcode и собрать — `swift-openapi-generator` как build-tool plugin сам сгенерирует сетевой клиент и модели из `openapi.yaml`
4. Запустить на симуляторе/устройстве

## Backend

Приложение работает с реальным REST API учебного бэкенда (см. `openapi.yaml` в корне проекта).

## Автор

Ramazan Nazaev
