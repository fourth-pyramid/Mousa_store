import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mousa_store/core/di/service_locator.dart';
import 'package:mousa_store/core/utils/context_extensions.dart';
import 'package:mousa_store/core/widgets/app_error_state.dart';
import 'package:mousa_store/core/widgets/app_skeletonizer.dart';
import 'package:mousa_store/core/widgets/auto_refresh_on_reconnect.dart';
import 'package:mousa_store/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:mousa_store/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:mousa_store/features/notification/presentation/bloc/notification_bloc.dart';
import 'package:mousa_store/features/notification/presentation/bloc/notification_state.dart';
import 'package:mousa_store/features/notification/presentation/widgets/notification_list.dart';
import 'package:mousa_store/features/notification/presentation/widgets/notification_tab.dart';
import 'package:skeletonizer/skeletonizer.dart';

class NotificationView extends StatefulWidget {
  const NotificationView({super.key});

  @override
  State<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends State<NotificationView>
    with AutoRefreshOnReconnect<NotificationView> {
  @override
  void onReconnect() {
    if (mounted) {
      unawaited(_bloc.getNotifications());
    }
  }

  late final NotificationBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = getIt<NotificationBloc>();
    unawaited(_bloc.getNotifications());
  }

  @override
  void dispose() {
    unawaited(_bloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _bloc),
      BlocProvider.value(value: getIt<CartBloc>()),
      BlocProvider.value(value: getIt<FavoriteBloc>()),
    ],
    child: Scaffold(
      appBar: AppBar(
        title: BlocSelector<NotificationBloc, NotificationState, int>(
          selector: (state) => state.unreadCount,
          builder: (context, unreadCount) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(context.l10n.notifications_text),
              if (unreadCount > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: context.colors.accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    unreadCount > 99 ? '99+' : '$unreadCount',
                    style: context.typography.caption.copyWith(
                      color: context.colors.onSecondary,
                      fontWeight: FontWeight.bold,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      body: BlocBuilder<NotificationBloc, NotificationState>(
        buildWhen: (previous, current) => previous.status != current.status,
        builder: (context, state) {
          if (state.status == NotificationStatus.loading) {
            return const _NotificationLoadingSkeleton();
          } else if (state.status == NotificationStatus.failure) {
            return AppErrorState(
              message:
                  state.errorMessage ?? context.l10n.error_while_loading_text,
              onRetry: () => unawaited(_bloc.getNotifications()),
            );
          } else if (state.status == NotificationStatus.success) {
            return Column(
              children: [
                BlocSelector<
                  NotificationBloc,
                  NotificationState,
                  ({int index, int all, int orders, int offers, int alerts})
                >(
                  selector: (state) {
                    if (state.status == NotificationStatus.success) {
                      return (
                        index: state.selectedIndex,
                        all: state.allCount,
                        orders: state.ordersCount,
                        offers: state.offersCount,
                        alerts: state.alertsCount,
                      );
                    }
                    return (index: 0, all: 0, orders: 0, offers: 0, alerts: 0);
                  },
                  builder: (context, data) => NotificationTabs(
                    selectedIndex: data.index,
                    allCount: data.all,
                    ordersCount: data.orders,
                    offersCount: data.offers,
                    alertsCount: data.alerts,
                    onChanged: (index) {
                      context.read<NotificationBloc>().setSelectedIndex(index);
                    },
                  ),
                ),
                const Expanded(child: NotificationList()),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    ),
  );
}

class _NotificationLoadingSkeleton extends StatelessWidget {
  const _NotificationLoadingSkeleton();

  @override
  Widget build(BuildContext context) => AppSkeletonizer(
    child: Column(
      children: [
        NotificationTabs(
          selectedIndex: 0,
          allCount: 12,
          ordersCount: 4,
          offersCount: 5,
          alertsCount: 3,
          onChanged: (_) {},
        ),
        Expanded(
          child: CustomScrollView(
            physics: const NeverScrollableScrollPhysics(),
            slivers: [
              SliverList.separated(
                itemCount: 6,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  color: context.colors.divider,
                ),
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Bone.circle(size: 44),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notification Title Placeholder',
                              style: context.typography.titleSmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'This is a placeholder notification message spanning two lines.',
                              style: context.typography.bodySmall,
                              maxLines: 2,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '24/12/2026 12:00 PM',
                              style: context.typography.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
