import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_empty_state.dart';
import 'package:mousa_store/features/notification/presentation/bloc/notification_bloc.dart';
import 'package:mousa_store/features/notification/presentation/bloc/notification_state.dart';
import 'package:mousa_store/features/notification/presentation/widgets/notification_item.dart';

class NotificationList extends StatefulWidget {
  const NotificationList({super.key});

  @override
  State<NotificationList> createState() => _NotificationListState();
}

class _NotificationListState extends State<NotificationList> {
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      unawaited(context.read<NotificationBloc>().loadMoreNotifications());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    return _scrollController.position.extentAfter <= 400;
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<NotificationBloc, NotificationState>(
        buildWhen: (previous, current) =>
            previous.filteredNotifications != current.filteredNotifications ||
            previous.status != current.status ||
            previous.isFetchingMore != current.isFetchingMore,
        builder: (context, state) {
          final filtered = state.filteredNotifications;
          if (filtered.isEmpty && state.status == NotificationStatus.success) {
            return AppEmptyState(
              title: context.l10n.notifications_text,
              description: context.l10n.no_notifications_message_text,
              icon: Icons.notifications_none_rounded,
            );
          }

          return ListView.builder(
            controller: _scrollController,
            padding: EdgeInsets.zero,
            itemCount: filtered.length + 1,
            itemBuilder: (context, index) {
              if (index == filtered.length) {
                if (state.isFetchingMore) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (state.currentPage < state.lastPage) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: OutlinedButton(
                        onPressed: () => unawaited(
                          context
                              .read<NotificationBloc>()
                              .loadMoreNotifications(),
                        ),
                        child: Text(
                          Localizations.localeOf(context).languageCode == 'ar'
                              ? 'تحميل المزيد'
                              : 'Load More',
                        ),
                      ),
                    ),
                  );
                }
                if (state.currentPage >= state.lastPage &&
                    filtered.isNotEmpty) {
                  return const Column(
                    children: [
                      SizedBox(height: 16),
                      _NotificationCaughtUpIndicator(),
                      SizedBox(height: 24),
                    ],
                  );
                }
                return const SizedBox.shrink();
              }
              final n = filtered[index];
              return NotificationItem(key: ValueKey(n.id), notification: n);
            },
          );
        },
      );
}

class _NotificationCaughtUpIndicator extends StatelessWidget {
  const _NotificationCaughtUpIndicator();

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      children: [
        SizedBox(
          width: 56,
          height: 56,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.colors.surface,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: context.colors.primary.withValues(alpha: 0.3),
                  blurRadius: 15,
                ),
              ],
            ),
            child: Icon(
              Icons.check,
              color: context.colors.textPrimary,
              size: 28,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.all_caught_up_message_text,
          style: context.typography.bodySmall.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
      ],
    ),
  );
}
