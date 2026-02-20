# Paginated Sliver list example

Flutter example app for dynamic paginated lists with `CustomScrollView` + slivers.

## What This Example Shows

- Mock paginated API (`100` users, page size `10`)
- Simulated fetch delay (`1s` per page)
- Infinite loading down and up (next/previous pages)
- Refetch of cached page when that page becomes visible again
- Sliver-based UI with pinned header (`SliverAppBar`) and dynamic list render styles
- Header status badge:
  - `Page X • Fetching Y...`
  - `Page X • Fetched`

## Main Files

- App entry: `lib/main.dart`
- Users screen: `lib/features/users/users_page.dart`
- Header sliver: `lib/features/users/widgets/users_header_widget.dart`
- Users row styles: `lib/features/users/widgets/users_list_widget.dart`
- Generic sliver pagination widget: `lib/core/pagination/paged_sections_list.dart`
- Generic pagination logic: `lib/core/pagination/paged_scroll_logic.dart`
- Mock API: `lib/features/users/data/mock_users_api.dart`

## Wire Another List

Use the same core stack for any other entity (products, events, posts, etc):

1. Create your model (example: `ProductRecord`).
2. Create API interface for that model by extending `PaginatedApi<T>`.
3. Implement a data source (`fetchPage(page)` + `totalPages`).
4. Create a feature logic class extending `PagedScrollLogic<T>`.
5. Build your screen with:
   - one `ScrollController`
   - `CustomScrollView`
   - optional header sliver
   - `PagedSectionsSliver<T>` for page sections and load/refetch callbacks
6. Pass your own row builder (`itemBuilder`) for the new item widget.

Minimal shape:

```dart
class ProductsLogic extends PagedScrollLogic<ProductRecord> {
  ProductsLogic({required ProductsApi api}) : super(api: api, initialPage: 1);
}
```

```dart
PagedSectionsSliver<ProductRecord>(
  scrollController: scrollController,
  pages: logic.pages,
  edgeLoadThreshold: 240,
  canLoadPrevious: logic.canLoadPreviousPage,
  canLoadNext: logic.canLoadNextPage,
  onVisiblePageChanged: logic.onVisiblePageChanged,
  onPreviousLoad: logic.loadPreviousPage,
  onNextLoad: logic.loadNextPage,
  itemBuilder: (context, product) => ProductRow(product: product),
)
```

## Run

```bash
flutter pub get
flutter run
```

## Test

```bash
flutter test
```
