# Mini Shop

A small Flutter shopping app built on top of the DummyJSON products API.

## Screenshots

| Home | Details | Cart |
| --- | --- | --- |
| ![Home](docs/screenshots/home.png) | ![Details](docs/screenshots/details.png) | ![Cart](docs/screenshots/cart.png) |

| Added to cart | Order success |
| --- | --- |
| ![Added to cart](docs/screenshots/add_to_cart.png) | ![Order success](docs/screenshots/order.png) |

| Checkout | Dark mode |
| --- | --- |
| ![Checkout](docs/screenshots/checkout.png) | ![Dark mode](docs/screenshots/dark.png) |

## Features

Required:

- Two column product grid with thumbnail, title, price and rating, loaded 10 at a time, with more loaded automatically near the bottom.
- Search bar with a 400ms debounce, backed by the search endpoint.
- Horizontal category chips, including an "All" chip, loaded from the API.
- Product details screen with a swipeable image gallery, title, brand, rating, stock, description and the discounted price next to the struck-through original.
- Cart with add from details, quantity +/-, remove, line totals, a grand total and a count badge on the app bar.
- Cart survives an app restart.
- Checkout screen with subtotal, a fixed $5 delivery fee and total. Placing an order clears the cart and shows a success screen.
- Loading, empty, error (with retry) and no-internet states, plus pull to refresh on the product list.

Bonus:

- Unit tests for the models, cubits and the debouncer, plus widget tests for the product card and the cart screen.
- Light/dark theme toggle, persisted across restarts.
- Hero animation from the grid thumbnail into the details screen.
- Cached network images with a shimmer placeholder while loading.

## Setup

Built with Flutter 3.44.6 and Dart 3.12.2.

```
flutter pub get
flutter run
flutter test
```

## State management

I used Cubit from flutter_bloc. I've worked with GetX before, but I picked Cubit here because the states are explicit (I'm not relying on reactive variables scattered across widgets), it's straightforward to test with bloc_test, and it keeps business logic out of the widgets instead of mixing it into controllers.

## Project structure

```
lib/
  core/     constants, the Dio client, error mapping, theme, small shared utilities
  data/     models, the API service and the repositories that wrap it
  logic/    one folder per cubit, each with its cubit and its state
  ui/       one folder per screen under screens/, plus shared widgets
  main.dart app bootstrap: shared preferences, api client, repositories
  app.dart  providers and the MaterialApp
```

## Some decisions

- Searching and picking a category are treated as mutually exclusive. Picking a category clears the search text, and searching resets the category back to "All". The API doesn't support combining both, so I didn't try to fake it in the UI.
- Prices are stored as integer cents everywhere outside the raw API response, not as doubles. Money math on doubles drifts; cents don't.
- Every load in ProductsCubit is tagged with an increasing request id. If a slow response comes back after a newer request has already started, it's dropped instead of overwriting the current state.
- The cart is saved as a JSON string in shared_preferences under a single key, decoded back into a list of CartItem on startup. If that string is ever corrupted, it falls back to an empty cart instead of crashing.

## APK

Download the latest build from [GitHub Releases](../../releases).

## Not done / would improve with more time

- No integration tests, only unit and widget tests.
- The product list isn't cached for offline browsing; it only shows the no-internet state and lets you retry.
- I haven't tested the iOS build on a real device, only checked that it builds.
