import 'package:flutter/material.dart';
import 'package:test124/features/users/models/user_record.dart';
import 'package:test124/features/users/widgets/users_list_widget.dart';

class UsersHeaderWidget extends StatelessWidget {
  const UsersHeaderWidget({
    required this.scrollOffsetNotifier,
    required this.renderStyle,
    required this.onRenderStyleChanged,
    required this.pinnedUsers,
    required this.totalCount,
    required this.visiblePage,
    required this.fetchingPage,
    super.key,
  });

  final ValueNotifier<double> scrollOffsetNotifier;
  final UsersListRenderStyle renderStyle;
  final ValueChanged<UsersListRenderStyle> onRenderStyleChanged;
  final List<UserRecord> pinnedUsers;
  final int totalCount;
  final int visiblePage;
  final int? fetchingPage;

  @override
  Widget build(BuildContext context) {
    const expandedHeight = 340.0;
    const collapsedHeight = kToolbarHeight;
    const collapseSwitchPoint = 0.35;

    return SliverAppBar(
      pinned: true,
      backgroundColor: Colors.white,
      expandedHeight: expandedHeight,
      collapsedHeight: kToolbarHeight + 10,
      title: ValueListenableBuilder<double>(
        valueListenable: scrollOffsetNotifier,
        builder: (context, offset, _) {
          final range = expandedHeight - collapsedHeight;
          final progress = (offset / range).clamp(0.0, 1.0);
          final isCollapsed = progress > collapseSwitchPoint;
          final titleColor = isCollapsed ? Colors.teal : Colors.white;
          return Row(
            children: [
              Text(
                'Users',
                style: TextStyle(color: titleColor),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isCollapsed ? Colors.teal.withAlpha(20) : Colors.white.withAlpha(40),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  fetchingPage == null
                      ? 'Page $visiblePage • Fetched'
                      : 'Page $visiblePage • Fetching $fetchingPage...',
                  style: TextStyle(
                    color: titleColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          );
        },
      ),
      actions: [
        ValueListenableBuilder<double>(
          valueListenable: scrollOffsetNotifier,
          builder: (context, offset, _) {
            final range = expandedHeight - collapsedHeight;
            final progress = (offset / range).clamp(0.0, 1.0);
            final isCollapsed = progress > collapseSwitchPoint;
            return DropdownButtonHideUnderline(
              child: DropdownButton<UsersListRenderStyle>(
                value: renderStyle,
                iconEnabledColor: isCollapsed ? Colors.teal : Colors.white,
                style: TextStyle(color: isCollapsed ? Colors.teal : Colors.white),
                dropdownColor: Colors.white,
                onChanged: (value) {
                  if (value == null) return;
                  onRenderStyleChanged(value);
                },
                items: const [
                  DropdownMenuItem(value: UsersListRenderStyle.compact, child: Text('Compact')),
                  DropdownMenuItem(value: UsersListRenderStyle.cards, child: Text('Cards')),
                  DropdownMenuItem(value: UsersListRenderStyle.accent, child: Text('Accent')),
                ],
              ),
            );
          },
        ),
        const SizedBox(width: 12),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0EA5E9), Color(0xFF14B8A6)],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 78, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Search, filter, and pin users',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 10),
                  const TextField(
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Search users (demo)',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _chip('All'),
                      _chip('Favorites'),
                      _chip('$totalCount total'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: pinnedUsers.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final user = pinnedUsers[index];
                        return Container(
                          width: 160,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(230),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(color: user.color, shape: BoxShape.circle),
                              ),
                              const SizedBox(height: 6),
                              Text('${user.firstName} ${user.lastName}', maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text('@${user.username}', maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text('Alias ${user.extraName}', maxLines: 1, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(66),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: const TextStyle(color: Colors.white)),
    );
  }
}
