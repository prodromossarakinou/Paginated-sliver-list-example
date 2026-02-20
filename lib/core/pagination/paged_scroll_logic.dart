import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:test124/core/pagination/paginated_api.dart';

class PagedScrollLogic<T> extends ChangeNotifier {
  PagedScrollLogic({
    required PaginatedApi<T> api,
    required this.initialPage,
  }) : _api = api {
    minLoadedPage = initialPage;
    maxLoadedPage = initialPage;
  }

  final PaginatedApi<T> _api;
  final int initialPage;

  final Map<int, List<T>> _pages = <int, List<T>>{};
  final Set<int> _pagesRefetching = <int>{};
  final Set<int> _fetchingPages = <int>{};

  bool isInitialLoading = true;
  bool isLoadingPrevious = false;
  bool isLoadingNext = false;

  late int minLoadedPage;
  late int maxLoadedPage;
  int refreshVersion = 0;
  int? _lastVisiblePage;
  bool _isDisposed = false;

  int? get currentVisiblePage => _lastVisiblePage;

  int? get primaryFetchingPage {
    if (_fetchingPages.isEmpty) {
      return null;
    }
    final sorted = _fetchingPages.toList()..sort();
    return sorted.first;
  }

  Map<int, List<T>> get pages {
    final sortedKeys = _pages.keys.toList()..sort();
    return <int, List<T>>{for (final page in sortedKeys) page: _pages[page] ?? const []};
  }

  List<int> get loadedPagesSorted => _pages.keys.toList()..sort();

  int get visibleCount {
    var total = 0;
    for (final users in _pages.values) {
      total += users.length;
    }
    return total;
  }

  bool get canLoadPreviousPage => minLoadedPage > 1;

  bool get canLoadNextPage => maxLoadedPage < _api.totalPages;

  Future<void> init() => _loadInitialPage();

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  Future<void> _loadInitialPage() async {
    _fetchingPages.add(initialPage);
    notifyListeners();
    final items = await _api.fetchPage(initialPage);
    _fetchingPages.remove(initialPage);
    if (_isDisposed) return;

    _pages[initialPage] = items;
    _lastVisiblePage ??= initialPage;
    isInitialLoading = false;
    refreshVersion++;
    notifyListeners();
  }

  Future<void> loadNextPage() async {
    if (isLoadingNext) return;

    final nextPage = maxLoadedPage + 1;
    if (nextPage > _api.totalPages || _pages.containsKey(nextPage)) {
      return;
    }

    isLoadingNext = true;
    _fetchingPages.add(nextPage);
    notifyListeners();

    final items = await _api.fetchPage(nextPage);
    _fetchingPages.remove(nextPage);
    if (_isDisposed) return;

    _pages[nextPage] = items;
    maxLoadedPage = nextPage;
    isLoadingNext = false;
    refreshVersion++;
    notifyListeners();
  }

  Future<void> loadPreviousPage() async {
    if (isLoadingPrevious) return;

    final previousPage = minLoadedPage - 1;
    if (previousPage < 1 || _pages.containsKey(previousPage)) {
      return;
    }

    isLoadingPrevious = true;
    _fetchingPages.add(previousPage);
    notifyListeners();

    final items = await _api.fetchPage(previousPage);
    _fetchingPages.remove(previousPage);
    if (_isDisposed) return;

    _pages[previousPage] = items;
    minLoadedPage = previousPage;
    isLoadingPrevious = false;
    refreshVersion++;
    notifyListeners();
  }

  void onVisiblePageChanged(int page) {
    if (_lastVisiblePage == null) {
      _lastVisiblePage = page;
      notifyListeners();
      unawaited(_refetchCachedPage(page));
      return;
    }

    if (_lastVisiblePage != page) {
      _lastVisiblePage = page;
      refreshVersion++;
      notifyListeners();
      unawaited(_refetchCachedPage(page));
    }
  }

  Future<void> _refetchCachedPage(int page) async {
    if (!_pages.containsKey(page) || _pagesRefetching.contains(page)) {
      return;
    }

    _pagesRefetching.add(page);
    _fetchingPages.add(page);
    final items = await _api.fetchPage(page);
    _pagesRefetching.remove(page);
    _fetchingPages.remove(page);
    if (_isDisposed) return;

    _pages[page] = items;
    refreshVersion++;
    notifyListeners();
  }
}
