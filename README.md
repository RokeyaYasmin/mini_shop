# Mini Shop

A small shopping app built with Flutter using the DummyJSON products API.

## Demo

A short walkthrough of the app: browsing, search, filters, details, cart and checkout.

[<img src="docs/screenshots/home.png" width="220" />](docs/demo/mini_shop_demo.mp4)

## Screenshots

| Home | Details | In cart | Cart |
| --- | --- | --- | --- |
| <img src="docs/screenshots/home.png" width="200" /> | <img src="docs/screenshots/details.png" width="200" /> | <img src="docs/screenshots/details_cart.png" width="200" /> | <img src="docs/screenshots/cart.png" width="200" /> |

| Checkout | Order placed | Dark mode |
| --- | --- | --- |
| <img src="docs/screenshots/place_order.png" width="200" /> | <img src="docs/screenshots/order_placed.png" width="200" /> | <img src="docs/screenshots/dark.png" width="200" /> |

### Dark mode

| Home | Details | Cart | Checkout | Order placed |
| --- | --- | --- | --- | --- |
| <img src="docs/screenshots/dark.png" width="200" /> | <img src="docs/screenshots/dark_details.png" width="200" /> | <img src="docs/screenshots/dark_cart.png" width="200" /> | <img src="docs/screenshots/dark_checkout.png" width="200" /> | <img src="docs/screenshots/dark_order_placed.png" width="200" /> |

## Download

Release APK: [app-release.apk](https://github.com/RokeyaYasmin/mini_shop/releases/latest)

## Features

- Paginated product grid, 2 columns, with infinite scroll loading more as you near the bottom.
- Quick add "+" button on each product card, with a live quantity badge once it's in the cart.
- Search with a 400ms debounce, backed by the API's search endpoint.
- Category filter chips loaded from the API, plus an "All" chip.
- Product details with a swipeable image gallery and discounted pricing next to the struck-through original price.
- Redesigned details, cart, checkout and order success screens.
- Cart with quantity +/- controls, line totals, and a count badge on the app bar.
- Quantity everywhere is capped at the product's available stock.
- Cart saved across app restarts.
- Checkout with a fixed $5 delivery fee and an order success screen.
- Loading, empty, error, and no-internet states, each with retry.
- Pull-to-refresh on the product list.
- Light theme with a sky blue accent, plus dark mode, with the choice persisted.
- Hero transition from the grid thumbnail into the details screen.
- Cached images with shimmer placeholders while they load.
- Responsive grid: 2 columns on phones, 3-4 columns on wider screens.

## Tech

- Flutter 3.44.6 (stable), also tested on 3.50.2 · Dart 3.12+
- `flutter_bloc` - Cubit-based state management for every screen.
- `equatable` - value equality on states and models, so rebuilds only happen when something actually changed.
- `dio` - HTTP client for the DummyJSON API.
- `shared_preferences` - local storage for the cart and the theme choice.
- `connectivity_plus` - checks the network before a request goes out, to detect the no-internet case.
- `cached_network_image` - disk/memory caching for product images.
- `shimmer` - loading placeholders for images and grid skeletons.
- `intl` - currency formatting for all prices.
- `cupertino_icons` - icon set.

## Getting started

```
flutter pub get
flutter run
flutter test
```

No API key or extra setup needed, the app talks straight to the public DummyJSON API. Android is what I tested on; the iOS build compiles as well.

## Tests

Unit and widget tests cover model parsing (`Product`, `CartItem`), cart totals and stock limits, the products cubit's pagination, the debouncer, and widget tests for the product card and the empty cart state.

```
flutter test
```

## State management

I used Cubit, from flutter_bloc. Each feature in this app has a small, well-defined set of states: loading, success, failure, loading more. That maps onto Cubit directly without extra ceremony. Every state change goes through `emit()`, so it's explicit and you can read a cubit top to bottom and know exactly what states it can produce. Widgets only read state and call methods on the cubit, nothing else, which keeps business logic out of the UI layer. States are immutable and compared with Equatable, so a widget only rebuilds when a value in the state actually changed, not on every emit. On top of that, cubits are plain Dart classes, no code generation, no framework magic, which makes them easy to test and easy to extend when a screen needs one more state.

## Architecture

Four layers: `core` holds cross-cutting pieces like the API client and error types, `data` holds models and the services/repositories that talk to the API and to storage, `logic` holds one cubit per feature, and `ui` holds screens and widgets. Data flows one way: UI calls a Cubit, the Cubit calls a Repository, the Repository calls a Service, and the result comes back as a typed `Result` all the way up to the UI.

```
lib/
├── core/
│   ├── constants/
│   │   └── api_constants.dart      # API base URL, page size, delivery fee
│   ├── errors/
│   │   ├── error_mapper.dart       # maps exceptions to Failures
│   │   └── failure.dart            # typed Failure classes
│   ├── navigation/
│   │   └── app_page_route.dart     # shared page transition
│   ├── network/
│   │   └── api_client.dart         # Dio client, connectivity check
│   ├── theme/
│   │   ├── app_colors.dart         # light/dark color palette, sky blue accent
│   │   ├── app_radius.dart
│   │   ├── app_spacing.dart
│   │   └── app_theme.dart          # light/dark ThemeData
│   └── utils/
│       ├── category_formatter.dart
│       ├── debouncer.dart
│       ├── price_formatter.dart
│       ├── responsive.dart         # responsive grid helpers
│       └── result.dart
├── data/
│   ├── models/                     # Product, Category, CartItem, ProductPage
│   ├── repositories/                # wrap services, return Result<T>
│   │   ├── cart_repository.dart
│   │   └── product_repository.dart
│   └── services/
│       ├── cart_storage.dart        # cart persistence
│       ├── product_api_service.dart # Dio calls
│       └── theme_storage.dart       # theme persistence
├── logic/
│   ├── cart/            # CartCubit + CartState
│   ├── categories/      # CategoriesCubit + CategoriesState
│   ├── product_detail/  # ProductDetailCubit + ProductDetailState
│   ├── products/        # ProductsCubit + ProductsState
│   └── theme/           # ThemeCubit
├── ui/
│   ├── screens/
│   │   ├── cart/
│   │   ├── checkout/
│   │   ├── home/
│   │   ├── order_success/
│   │   └── product_detail/
│   └── widgets/         # product card, chips, price text, shimmer, quantity stepper, etc.
├── app.dart             # providers + MaterialApp
└── main.dart            # bootstrap: shared preferences, api client, repositories
```

## Implementation notes

- Prices are stored in cents as `int` so totals never hit floating point rounding issues.
- Every products request carries a request id; older responses are ignored so fast typing or quick chip switching never shows stale results.
- Search and categories: picking a category clears the search, and searching resets the filter to All. This keeps results predictable since the API doesn't support both together.
- Network errors are mapped to typed failures, so the UI can tell a no-internet case from a server error and show the right screen.
- If loading the next page fails, the existing list stays and a retry row appears at the bottom.
- The cart is stored as JSON in shared_preferences and loaded before the first frame, so the badge is correct right away. Corrupt data falls back to an empty cart instead of crashing.
- The grid is responsive: 2 columns on phones and 3-4 on wider screens so cards don't look stretched on tablets.

## What I'd add next

- Integration tests covering the main shopping flow end to end.
- Offline caching of the product list for when there's no connection.
- A wishlist, so items can be saved without adding them to the cart.
