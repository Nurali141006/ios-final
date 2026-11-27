# Clothing Store — магазин одежды на Flutter

Учебный финальный проект: мобильный магазин одежды.
Товары загружаются из открытого REST API [Fake Store API](https://fakestoreapi.com)
(категории `men's clothing` и `women's clothing`).

<!--
Скриншоты: положите файлы в docs/screenshots/ и раскомментируйте блок.

| Каталог | Товар | Корзина | Тёмная тема |
|---|---|---|---|
| ![](docs/screenshots/catalog.png) | ![](docs/screenshots/product.png) | ![](docs/screenshots/cart.png) | ![](docs/screenshots/dark.png) |
-->

## Возможности

### 🎁 Акция «Купи 5 — плати за 4»
На каждые 5 штук в корзине самая дешёвая штука — бесплатно (10 штук → 2 бесплатно).
В корзине — полоска прогресса «до подарка ещё N товаров», метка «в подарок» у товара,
зачёркнутая цена и строка скидки в итогах.

### Магазин
- [x] **Каталог** с загрузкой из API и тремя состояниями: загрузка → список → ошибка с кнопкой «Повторить»
- [x] **Pull-to-Refresh** в каталоге
- [x] **Фильтр по категориям** (Все / Мужчинам / Женщинам) и **сортировка** (цена, рейтинг)
- [x] **Поиск с debounce** (400 мс) по названию и категории
- [x] **Быстрое добавление в корзину** прямо с карточки
- [x] **Экран товара** с Hero-анимацией картинки
- [x] **Избранное** ♡ — сохраняется на диск и открывается даже без интернета
- [x] **Корзина**: изменение количества, удаление свайпом, очистка, оформление заказа
- [x] **Вход** через API, токен хранится в `flutter_secure_storage` (Keychain / Keystore)

### Интерфейс
- [x] **Нижняя навигация**: Каталог / Избранное / Корзина / Профиль со счётчиками
- [x] **Профиль**: аккаунт, статистика, выбор темы (светлая / системная / тёмная)
- [x] **Тема** сохраняется и загружается до `runApp()`
- [x] **Адаптивная вёрстка** без overflow — проверено тестами на 320×568, 568×320 и 1024×768
- [x] **Синхронизация между экранами**: счётчики на вкладках обновляются мгновенно
- [x] **Сохранение корзины** — переживает полный перезапуск приложения
- [x] **GoRouter** и **deep link** `narxoz://store/product/<id>`
- [x] **Своя иконка и splash-экран**

## Структура проекта

```
lib/
├── main.dart                 # точка входа: чтение данных с диска до runApp(), провайдеры
├── models/                   # данные и чистая логика
│   ├── product.dart          #   Product, Rating + JSON
│   ├── cart_item.dart        #   CartItem + JSON
│   └── cart_promotion.dart   #   расчёт акции «Купи 5 — плати за 4»
├── services/                 # работа с внешним миром
│   ├── api_service.dart      #   HTTP-запросы к Fake Store API
│   ├── storage_service.dart  #   SharedPreferences: корзина, избранное, тема
│   └── secure_storage_service.dart  # зашифрованное хранение токена
├── providers/                # состояние приложения (ChangeNotifier)
│   ├── products_provider.dart  # каталог, загрузка, поиск, фильтр, сортировка
│   ├── cart_provider.dart      # корзина и скидка
│   ├── favorites_provider.dart # избранное
│   ├── theme_provider.dart     # тема
│   └── auth_provider.dart      # вход / выход
├── router/
│   └── app_router.dart       # маршруты, нижняя навигация, deep links
├── screens/                  # экраны
│   ├── main_shell.dart       #   каркас с нижней навигацией
│   ├── catalog_screen.dart
│   ├── product_detail_screen.dart
│   ├── favorites_screen.dart
│   ├── cart_screen.dart
│   ├── profile_screen.dart
│   └── login_screen.dart
├── theme/
│   └── app_theme.dart        # единая светлая и тёмная тема
├── utils/
│   └── formatters.dart       # цена, категории, склонение «1 товар / 5 товаров»
└── widgets/                  # переиспользуемые виджеты
```

## Архитектура

```
UI (screens, widgets)
   │  context.watch / select — в build, перерисовка при изменениях
   │  context.read           — в обработчиках нажатий
   ▼
Providers (ChangeNotifier)  — состояние и логика
   ▼
Services                    — HTTP, SharedPreferences, Secure Storage
   ▼
Models                      — Product.fromJson / toJson
```

## Маршруты

| Адрес | Экран |
|---|---|
| `/` | Каталог (вкладка) |
| `/product/:id` | Товар внутри вкладки «Каталог» |
| `/favorites` | Избранное (вкладка) |
| `/favorites/product/:id` | Товар внутри вкладки «Избранное» |
| `/cart` | Корзина (вкладка) |
| `/profile` | Профиль (вкладка) |
| `/login` | Вход — поверх нижней навигации |

## Технологии

| Пакет | Назначение |
|---|---|
| `provider` | управление состоянием |
| `http` | запросы к REST API |
| `shared_preferences` | хранение корзины, избранного и темы |
| `flutter_secure_storage` | зашифрованное хранение токена |
| `go_router` | навигация и deep links |
| `flutter_launcher_icons` | генерация иконки (dev) |
| `flutter_native_splash` | генерация splash-экрана (dev) |

## Запуск

```bash
flutter pub get
flutter run
```

> На Windows для сборки с плагинами нужно включить «Режим разработчика»
> (`start ms-settings:developers`).

**Тестовый аккаунт** (Fake Store API): `mor_2314` / `83r5^_`
На экране входа есть кнопка «Заполнить тестовым аккаунтом».

## Проверка deep link

```bash
# Android
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/1"

# iOS-симулятор
xcrun simctl openurl booted "narxoz://store/product/1"
```

Одежда в API — товары с id **1–4** и **15–20**. Для других id откроется «Товар не найден».

## Тесты

```bash
flutter test
```

69 тестов. Покрыто: разбор JSON (`int`/`double` цена), логика корзины и её
сохранение, расчёт акции, избранное, тема, поиск и debounce, вход и хранение
токена, маршруты и deep links (с фейковым HTTP-клиентом).

`test/layout_test.dart` открывает каждый экран на маленьком телефоне,
в альбомной ориентации и на планшете, с обычным и крупным шрифтом —
и падает, если где-то есть RenderFlex overflow.

## Перегенерация иконки и splash

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Настройки — в `flutter_launcher_icons.yaml` и `flutter_native_splash.yaml`,
исходные картинки — в `assets/icon/`.
