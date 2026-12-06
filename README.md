# Clothing Store — Flutter Shopping App

Final course project: a mobile clothing store built with Flutter.
Products are loaded from the public REST API [DummyJSON](https://dummyjson.com)
(clothing, shoes and bags categories: `mens-shirts`, `tops`, `womens-dresses`,
`mens-shoes`, `womens-shoes`, `womens-bags`).

> The app's interface is in Russian.

<!--
Screenshots: put the files into docs/screenshots/ and uncomment this block.

| Catalog | Product | Cart | Dark theme |
|---|---|---|---|
| ![](docs/screenshots/catalog.png) | ![](docs/screenshots/product.png) | ![](docs/screenshots/cart.png) | ![](docs/screenshots/dark.png) |
-->

## Features

### 🎁 "Buy 5 — Pay for 4" promotion
For every 5 items in the cart, the cheapest one is free (10 items → 2 free).
The cart shows a progress bar ("N more items until your gift"), a "gift" label
on the free item, a crossed-out price and a discount line in the totals.

### Store
- [x] **Catalog** loaded from the API with three states: loading → list → error with a **Retry** button
- [x] **Pull-to-Refresh** in the catalog
- [x] **Category filter** (All / Shirts / Tops / Dresses / Shoes / Bags) and **sorting** (price, rating)
- [x] **Search with debounce** (400 ms) by title and category (in English and Russian)
- [x] **Quick add to cart** right from the product card
- [x] **Product screen** with a Hero animation and a **photo carousel** (PageView with page dots)
- [x] **Favorites** ♡ — saved to disk and available even offline
- [x] **Cart**: change quantity, swipe to delete, clear, checkout
- [x] **Login** via the API; the token is stored in `flutter_secure_storage` (Keychain / Keystore)

### Interface
- [x] **Bottom navigation**: Catalog / Favorites / Cart / Profile with count badges
- [x] **Profile**: account, statistics, theme picker (light / system / dark)
- [x] **Theme** is saved and loaded before `runApp()`
- [x] **Responsive layout** with no overflow — verified by tests at 320×568, 568×320 and 1024×768
- [x] **Cross-screen sync**: tab badges update instantly
- [x] **Persistent cart** — survives a full app restart
- [x] **GoRouter** and **deep link** `narxoz://store/product/<id>`
- [x] **Custom app icon and splash screen**

## Project structure

```
lib/
├── main.dart                 # entry point: reads saved data before runApp(), sets up providers
├── models/                   # data and pure logic
│   ├── product.dart          #   Product, Rating + JSON
│   ├── cart_item.dart        #   CartItem + JSON
│   └── cart_promotion.dart   #   "Buy 5 — Pay for 4" calculation
├── services/                 # talking to the outside world
│   ├── api_service.dart      #   HTTP requests to DummyJSON
│   ├── storage_service.dart  #   SharedPreferences: cart, favorites, theme
│   └── secure_storage_service.dart  # encrypted token storage
├── providers/                # app state (ChangeNotifier)
│   ├── products_provider.dart  # catalog, loading, search, filter, sorting
│   ├── cart_provider.dart      # cart and discount
│   ├── favorites_provider.dart # favorites
│   ├── theme_provider.dart     # theme
│   └── auth_provider.dart      # login / logout
├── router/
│   └── app_router.dart       # routes, bottom navigation, deep links
├── screens/                  # screens
│   ├── main_shell.dart       #   shell with bottom navigation
│   ├── catalog_screen.dart
│   ├── product_detail_screen.dart
│   ├── favorites_screen.dart
│   ├── cart_screen.dart
│   ├── profile_screen.dart
│   └── login_screen.dart
├── theme/
│   └── app_theme.dart        # shared light and dark theme
├── utils/
│   └── formatters.dart       # price, category labels, Russian plural forms
└── widgets/                  # reusable widgets
```

## Architecture

```
UI (screens, widgets)
   │  context.watch / select — in build(), rebuilds on changes
   │  context.read           — in tap handlers
   ▼
Providers (ChangeNotifier)  — state and logic
   ▼
Services                    — HTTP, SharedPreferences, Secure Storage
   ▼
Models                      — Product.fromJson / toJson
```

## Routes

| Path | Screen |
|---|---|
| `/` | Catalog (tab) |
| `/product/:id` | Product inside the Catalog tab |
| `/favorites` | Favorites (tab) |
| `/favorites/product/:id` | Product inside the Favorites tab |
| `/cart` | Cart (tab) |
| `/profile` | Profile (tab) |
| `/login` | Login — shown above the bottom navigation |

## Tech stack

| Package | Purpose |
|---|---|
| `provider` | state management |
| `http` | REST API requests |
| `shared_preferences` | storing cart, favorites and theme |
| `flutter_secure_storage` | encrypted token storage |
| `go_router` | navigation and deep links |
| `flutter_launcher_icons` | app icon generation (dev) |
| `flutter_native_splash` | splash screen generation (dev) |

## Getting started

```bash
flutter pub get
flutter run
```

> On Windows, building with plugins requires Developer Mode
> (`start ms-settings:developers`).

**Test account** (DummyJSON): `emilys` / `emilyspass`
The login screen has a button that fills in the test account.

## Testing deep links

```bash
# Android
adb shell am start -a android.intent.action.VIEW -d "narxoz://store/product/83"

# iOS Simulator
xcrun simctl openurl booted "narxoz://store/product/83"
```

Clothing items in the API have ids **83–92**, **162–166**, **172–181** and **185–189**.
Any other id opens a "Product not found" screen.

## Tests

```bash
flutter test
```

75 tests covering: JSON parsing (`int`/`double` price), cart logic and
persistence, the promotion calculation, favorites, theme, search and debounce,
login and token storage, routes and deep links (using a fake HTTP client).

`test/layout_test.dart` opens every screen on a small phone, in landscape and
on a tablet, with normal and large text — and fails if any RenderFlex overflow
occurs.

## Regenerating the icon and splash screen

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

Settings are in `flutter_launcher_icons.yaml` and `flutter_native_splash.yaml`;
source images are in `assets/icon/`.
