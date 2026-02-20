import 'package:flutter/material.dart';
import 'package:test124/core/pagination/paged_sections_list.dart';
import 'package:test124/features/users/models/user_record.dart';

enum UsersListRenderStyle {
  compact,
  cards,
  accent,
}

class UsersListWidget extends StatelessWidget {
  const UsersListWidget({
    required this.scrollController,
    required this.pages,
    required this.edgeLoadThreshold,
    required this.canLoadPrevious,
    required this.canLoadNext,
    required this.renderStyle,
    required this.onVisiblePageChanged,
    required this.onPreviousLoad,
    required this.onNextLoad,
    super.key,
  });

  final ScrollController scrollController;
  final Map<int, List<UserRecord>> pages;
  final double edgeLoadThreshold;
  final bool canLoadPrevious;
  final bool canLoadNext;
  final UsersListRenderStyle renderStyle;
  final ValueChanged<int> onVisiblePageChanged;
  final Future<void> Function() onPreviousLoad;
  final Future<void> Function() onNextLoad;

  Widget _buildCompactRow(UserRecord user) {
    final verticalPadding = 8.0 + ((user.id % 3) * 6.0);
    return Container(
      color: user.color.withAlpha(20),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: verticalPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(child: Text('${user.id}')),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${user.firstName} ${user.lastName}'),
                Text(
                  '@${user.username} • ${user.email} • Age ${user.age} • Alias ${user.extraName}',
                ),
              ],
            ),
          ),
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(color: user.color, shape: BoxShape.circle),
          ),
        ],
      ),
    );
  }

  Widget _buildCardRow(UserRecord user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Card(
        color: user.color.withAlpha(26),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(color: user.color, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Text('${user.id}', style: const TextStyle(fontSize: 11)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${user.firstName} ${user.lastName} (${user.extraName})\n${user.email}',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccentRow(UserRecord user) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: user.color, width: 5)),
        color: Colors.black.withAlpha(8),
      ),
      child: ListTile(
        dense: user.id.isEven,
        title: Text('${user.firstName} ${user.lastName}'),
        subtitle: Text('Alias: ${user.extraName}  •  @${user.username}'),
        trailing: Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: user.color, shape: BoxShape.circle),
        ),
      ),
    );
  }

  Widget _buildRow(UserRecord user) {
    switch (renderStyle) {
      case UsersListRenderStyle.compact:
        return _buildCompactRow(user);
      case UsersListRenderStyle.cards:
        return _buildCardRow(user);
      case UsersListRenderStyle.accent:
        return _buildAccentRow(user);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PagedSectionsSliver<UserRecord>(
      scrollController: scrollController,
      pages: pages,
      edgeLoadThreshold: edgeLoadThreshold,
      canLoadPrevious: canLoadPrevious,
      canLoadNext: canLoadNext,
      onVisiblePageChanged: onVisiblePageChanged,
      onPreviousLoad: onPreviousLoad,
      onNextLoad: onNextLoad,
      itemBuilder: (context, user) => _buildRow(user),
    );
  }
}
