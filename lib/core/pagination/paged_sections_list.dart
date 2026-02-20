import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class PagedSectionsSliver<T> extends StatefulWidget {
  const PagedSectionsSliver({
    required this.scrollController,
    required this.pages,
    required this.edgeLoadThreshold,
    required this.canLoadPrevious,
    required this.canLoadNext,
    required this.onVisiblePageChanged,
    required this.onPreviousLoad,
    required this.onNextLoad,
    required this.itemBuilder,
    super.key,
  });

  final ScrollController scrollController;
  final Map<int, List<T>> pages;
  final double edgeLoadThreshold;
  final bool canLoadPrevious;
  final bool canLoadNext;
  final ValueChanged<int> onVisiblePageChanged;
  final Future<void> Function() onPreviousLoad;
  final Future<void> Function() onNextLoad;
  final Widget Function(BuildContext context, T item) itemBuilder;

  @override
  State<PagedSectionsSliver<T>> createState() => _PagedSectionsSliverState<T>();
}

class _PagedSectionsSliverState<T> extends State<PagedSectionsSliver<T>> {
  final Map<int, GlobalKey> _pageKeys = <int, GlobalKey>{};

  bool _isRequestingPrevious = false;
  bool _isRequestingNext = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScrollChanged);
    _syncPageKeys();
    _scheduleVisiblePageProbe();
  }

  @override
  void didUpdateWidget(covariant PagedSectionsSliver<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_onScrollChanged);
      widget.scrollController.addListener(_onScrollChanged);
    }

    _syncPageKeys();
    _scheduleVisiblePageProbe();
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScrollChanged);
    super.dispose();
  }

  void _syncPageKeys() {
    final pages = widget.pages.keys.toSet();

    for (final page in pages) {
      _pageKeys.putIfAbsent(page, GlobalKey.new);
    }

    _pageKeys.removeWhere((page, _) => !pages.contains(page));
  }

  void _scheduleVisiblePageProbe() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _reportVisiblePage();
      _probeEdgesWithoutUserScroll();
    });
  }

  void _onScrollChanged() {
    if (!widget.scrollController.hasClients) {
      return;
    }

    _reportVisiblePage();
    _maybeLoadByEdge(widget.scrollController.position);
  }

  void _probeEdgesWithoutUserScroll() {
    if (!widget.scrollController.hasClients) {
      return;
    }

    final metrics = widget.scrollController.position;
    final isScrollable = metrics.maxScrollExtent > 0;
    if (!isScrollable && widget.canLoadNext) {
      _triggerNextLoad();
    }
  }

  void _maybeLoadByEdge(ScrollMetrics metrics) {
    if (widget.canLoadPrevious && metrics.pixels < widget.edgeLoadThreshold) {
      _triggerPreviousLoad();
    }

    if (widget.canLoadNext && metrics.pixels > metrics.maxScrollExtent - widget.edgeLoadThreshold) {
      _triggerNextLoad();
    }
  }

  Future<void> _triggerPreviousLoad() async {
    if (_isRequestingPrevious || !widget.scrollController.hasClients) {
      return;
    }

    _isRequestingPrevious = true;

    final oldOffset = widget.scrollController.offset;
    final oldMaxExtent = widget.scrollController.position.maxScrollExtent;

    await widget.onPreviousLoad();

    if (!mounted || !widget.scrollController.hasClients) {
      _isRequestingPrevious = false;
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!widget.scrollController.hasClients) {
        _isRequestingPrevious = false;
        return;
      }

      final newMaxExtent = widget.scrollController.position.maxScrollExtent;
      final delta = (newMaxExtent - oldMaxExtent).clamp(0.0, double.infinity);
      final target = (oldOffset + delta).clamp(
        widget.scrollController.position.minScrollExtent,
        widget.scrollController.position.maxScrollExtent,
      );
      widget.scrollController.jumpTo(target);
      _isRequestingPrevious = false;
    });
  }

  Future<void> _triggerNextLoad() async {
    if (_isRequestingNext) {
      return;
    }

    _isRequestingNext = true;
    await widget.onNextLoad();
    _isRequestingNext = false;
  }

  void _reportVisiblePage() {
    if (!widget.scrollController.hasClients) {
      return;
    }

    final viewportTop = widget.scrollController.position.pixels;
    final viewportBottom = viewportTop + widget.scrollController.position.viewportDimension;

    int? bestPage;
    double bestOverlap = 0;
    double? bestDistanceFromCenter;

    final sortedPages = widget.pages.keys.toList()..sort();
    final viewportCenter = viewportTop + ((viewportBottom - viewportTop) / 2);

    for (final page in sortedPages) {
      final pageContext = _pageKeys[page]?.currentContext;
      final pageRenderObject = pageContext?.findRenderObject();

      if (pageRenderObject == null || !pageRenderObject.attached) {
        continue;
      }

      final viewport = RenderAbstractViewport.of(pageRenderObject);
      if (viewport == null) {
        continue;
      }

      final pageTop = viewport.getOffsetToReveal(pageRenderObject, 0.0).offset;
      final pageBottom = viewport.getOffsetToReveal(pageRenderObject, 1.0).offset;
      final pageStart = math.min(pageTop, pageBottom);
      final pageEnd = math.max(pageTop, pageBottom);
      final overlap = math
          .max(0.0, math.min(viewportBottom, pageEnd) - math.max(viewportTop, pageStart))
          .toDouble();
      final clampedCenter = viewportCenter.clamp(pageStart, pageEnd);
      final distanceFromCenter = (clampedCenter - viewportCenter).abs();

      if (overlap > bestOverlap) {
        bestOverlap = overlap;
        bestPage = page;
      }

      if (bestOverlap == 0 &&
          (bestDistanceFromCenter == null || distanceFromCenter < bestDistanceFromCenter)) {
        bestDistanceFromCenter = distanceFromCenter;
        bestPage = page;
      }
    }

    bestPage ??= sortedPages.isNotEmpty ? sortedPages.first : null;

    if (bestPage != null) {
      widget.onVisiblePageChanged(bestPage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sortedPages = widget.pages.keys.toList()..sort();

    return SliverMainAxisGroup(
      slivers: [
        for (final page in sortedPages)
          SliverList.builder(
            key: _pageKeys[page],
            itemCount: widget.pages[page]?.length ?? 0,
            itemBuilder: (context, index) {
              final items = widget.pages[page] ?? <T>[];
              return widget.itemBuilder(context, items[index]);
            },
          ),
      ],
    );
  }
}
