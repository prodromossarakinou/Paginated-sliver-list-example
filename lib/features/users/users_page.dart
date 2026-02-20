import 'package:flutter/material.dart';
import 'package:test124/features/users/data/mock_users_api.dart';
import 'package:test124/features/users/logic/users_pagination_logic.dart';
import 'package:test124/features/users/models/user_record.dart';
import 'package:test124/features/users/users_config.dart';
import 'package:test124/features/users/widgets/users_header_widget.dart';
import 'package:test124/features/users/widgets/users_list_widget.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  late final UsersPaginationLogic _logic;
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _scrollOffsetNotifier = ValueNotifier<double>(0);

  UsersListRenderStyle _renderStyle = UsersListRenderStyle.compact;

  @override
  void initState() {
    super.initState();
    _logic = UsersPaginationLogic(api: MockUsersApi());
    _logic.init();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      _scrollOffsetNotifier.value = _scrollController.offset;
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _scrollOffsetNotifier.dispose();
    _logic.dispose();
    super.dispose();
  }

  List<UserRecord> _pinnedUsersFromPages(Map<int, List<UserRecord>> pages) {
    final users = <UserRecord>[];
    final sorted = pages.keys.toList()..sort();
    for (final page in sorted) {
      users.addAll(pages[page] ?? const <UserRecord>[]);
      if (users.length >= 8) {
        break;
      }
    }
    return users.take(8).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _logic,
      builder: (context, _) {
        final pages = _logic.pages;

        return Scaffold(
          backgroundColor: Colors.white,
          body: _logic.isInitialLoading
              ? const Center(child: CircularProgressIndicator())
              : CustomScrollView(
                  controller: _scrollController,
                  slivers: [
                    UsersHeaderWidget(
                      scrollOffsetNotifier: _scrollOffsetNotifier,
                      renderStyle: _renderStyle,
                      onRenderStyleChanged: (value) {
                        setState(() => _renderStyle = value);
                      },
                      pinnedUsers: _pinnedUsersFromPages(pages),
                      totalCount: _logic.visibleCount,
                      visiblePage: _logic.currentVisiblePage ?? _logic.minLoadedPage,
                      fetchingPage: _logic.primaryFetchingPage,
                    ),
                    if (_logic.isLoadingPrevious)
                      const SliverToBoxAdapter(
                        child: LinearProgressIndicator(minHeight: 2),
                      ),
                    if (pages.isNotEmpty)
                      SliverPadding(
                        padding: const EdgeInsets.all(12),
                        sliver: UsersListWidget(
                          scrollController: _scrollController,
                          pages: pages,
                          edgeLoadThreshold: kEdgeLoadThreshold,
                          canLoadPrevious: _logic.canLoadPreviousPage,
                          canLoadNext: _logic.canLoadNextPage,
                          renderStyle: _renderStyle,
                          onVisiblePageChanged: _logic.onVisiblePageChanged,
                          onPreviousLoad: _logic.loadPreviousPage,
                          onNextLoad: _logic.loadNextPage,
                        ),
                      ),
                    if (pages.isEmpty)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(top: 60),
                          child: Center(child: Text('No users found')),
                        ),
                      ),
                    if (_logic.isLoadingNext)
                      const SliverToBoxAdapter(
                        child: LinearProgressIndicator(minHeight: 2),
                      ),
                    SliverToBoxAdapter(
                      child: SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
