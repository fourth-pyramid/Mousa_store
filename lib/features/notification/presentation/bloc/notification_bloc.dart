import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mousa_store/core/utils/event_transformers.dart';
import 'package:mousa_store/features/notification/data/datasources/push_notification_service.dart';
import 'package:mousa_store/features/notification/data/models/notification_model.dart';
import 'package:mousa_store/features/notification/domain/usecases/get_notifications_use_case.dart';
import 'package:mousa_store/features/notification/presentation/bloc/notification_event.dart';
import 'package:mousa_store/features/notification/presentation/bloc/notification_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class NotificationBloc
    extends Bloc<NotificationEvent, NotificationState> {
  NotificationBloc({required GetNotificationsUseCase getNotificationsUseCase})
    : _getNotificationsUseCase = getNotificationsUseCase,
      super(const NotificationState()) {
    on<NotificationFetchRequested>(_onNotificationFetchRequested);
    on<NotificationLoadMoreRequested>(
      _onNotificationLoadMoreRequested,
      transformer: droppable(),
    );
    on<NotificationFilterChanged>(_onNotificationFilterChanged);
    on<NotificationMarkReadRequested>(_onNotificationMarkReadRequested);
    on<NotificationForegroundReceived>(_onForegroundReceived);

    _foregroundSub = PushNotificationService.onForegroundMessage.listen(
      (notification) => add(NotificationForegroundReceived(notification)),
    );

    unawaited(_loadReadNotifications());
  }

  final GetNotificationsUseCase _getNotificationsUseCase;
  StreamSubscription<NotificationModel>? _foregroundSub;
  CancelToken? _cancelToken;
  bool _isFetching = false;
  final Set<int> _readNotificationIds = {};
  static const String _readNotificationsKey = 'read_notifications';

  Future<void> _loadReadNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final readIds = prefs.getStringList(_readNotificationsKey) ?? [];
      _readNotificationIds.addAll(readIds.map(int.parse));
    } on Object catch (_) {
      // Ignore errors loading preferences
    }
  }

  Future<void> _saveReadNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final readIds = _readNotificationIds.map((id) => id.toString()).toList();
      await prefs.setStringList(_readNotificationsKey, readIds);
    } on Object catch (_) {
      // Ignore errors saving preferences
    }
  }

  Future<void> _onNotificationFetchRequested(
    NotificationFetchRequested event,
    Emitter<NotificationState> emit,
  ) async {
    if (_isFetching) return;
    _isFetching = true;

    _cancelToken?.cancel('Cancelled by a newer notifications request');
    final cancelToken = CancelToken();
    _cancelToken = cancelToken;

    emit(state.copyWith(status: NotificationStatus.loading, currentPage: 1));

    try {
      final result = await _getNotificationsUseCase(
        ordersOnly: state.selectedIndex == 1,
        cancelToken: cancelToken,
      );
      if (cancelToken.isCancelled || isClosed) return;

      result.fold(
        (failure) => emit(
          state.copyWith(
            status: NotificationStatus.failure,
            errorMessage: failure.errorMessage,
          ),
        ),
        (pageData) => emit(
          _createSuccessState(
            notifications: pageData.notifications,
            index: state.selectedIndex,
            currentPage: pageData.currentPage,
            lastPage: pageData.lastPage,
            total: pageData.total,
          ),
        ),
      );
    } finally {
      _isFetching = false;
    }
  }

  Future<void> _onNotificationLoadMoreRequested(
    NotificationLoadMoreRequested event,
    Emitter<NotificationState> emit,
  ) async {
    if (_isFetching || state.currentPage >= state.lastPage) return;
    _isFetching = true;

    emit(state.copyWith(isFetchingMore: true));

    try {
      final nextPage = state.currentPage + 1;
      final result = await _getNotificationsUseCase(
        page: nextPage,
        ordersOnly: state.selectedIndex == 1,
        cancelToken: _cancelToken,
      );
      if (isClosed) return;

      result.fold(
        (_) => emit(state.copyWith(isFetchingMore: false)),
        (pageData) {
          final updatedNotifications = List<NotificationModel>.from(
            state.notifications,
          )..addAll(pageData.notifications);

          emit(
            _createSuccessState(
              notifications: updatedNotifications,
              index: state.selectedIndex,
              currentPage: pageData.currentPage,
              lastPage: pageData.lastPage,
              total: pageData.total,
            ),
          );
        },
      );
    } finally {
      _isFetching = false;
    }
  }

  void _onNotificationFilterChanged(
    NotificationFilterChanged event,
    Emitter<NotificationState> emit,
  ) {
    emit(
      _createSuccessState(
        notifications: state.notifications,
        index: event.index,
        currentPage: state.currentPage,
        lastPage: state.lastPage,
        total: state.total,
      ),
    );
  }

  void _onNotificationMarkReadRequested(
    NotificationMarkReadRequested event,
    Emitter<NotificationState> emit,
  ) {
    _readNotificationIds.add(event.notificationId);
    unawaited(_saveReadNotifications());

    final unreadCount = state.notifications
        .where((n) => !n.isRead && !_readNotificationIds.contains(n.id))
        .length;

    emit(
      state.copyWith(
        notifications: List.from(state.notifications),
        filteredNotifications: List.from(state.filteredNotifications),
        unreadCount: unreadCount,
      ),
    );
  }

  void _onForegroundReceived(
    NotificationForegroundReceived event,
    Emitter<NotificationState> emit,
  ) {
    final alreadyExists = state.notifications.any(
      (n) => n.id == event.notification.id,
    );
    if (alreadyExists) return;

    final updated = [event.notification, ...state.notifications];
    final newTotal = state.total > 0 ? state.total + 1 : updated.length;
    emit(
      _createSuccessState(
        notifications: updated,
        index: state.selectedIndex,
        currentPage: state.currentPage,
        lastPage: state.lastPage,
        total: newTotal,
      ),
    );
  }

  @override
  Future<void> close() async {
    _cancelToken?.cancel('NotificationBloc closed');
    await _foregroundSub?.cancel();
    return super.close();
  }

  NotificationState _createSuccessState({
    required List<NotificationModel> notifications,
    required int index,
    required int currentPage,
    required int lastPage,
    required int total,
  }) {
    final filtered = _filterNotifications(notifications, index);
    final unreadCount = notifications
        .where((n) => !n.isRead && !_readNotificationIds.contains(n.id))
        .length;
    return state.copyWith(
      status: NotificationStatus.success,
      notifications: notifications,
      filteredNotifications: filtered,
      selectedIndex: index,
      allCount: total,
      ordersCount: notifications
          .where(
            (n) =>
                n.type == NotificationType.orderStatus ||
                n.type == NotificationType.order,
          )
          .length,
      offersCount: notifications
          .where(
            (n) =>
                n.type == NotificationType.cartOffer ||
                n.type == NotificationType.favoriteOffer ||
                n.type == NotificationType.specialOffer,
          )
          .length,
      alertsCount: notifications
          .where(
            (n) =>
                n.type == NotificationType.lowStock ||
                n.type == NotificationType.lowStockFavorite ||
                n.type == NotificationType.limitedStock,
          )
          .length,
      currentPage: currentPage,
      lastPage: lastPage,
      total: total,
      unreadCount: unreadCount,
      isFetchingMore: false,
    );
  }

  List<NotificationModel> _filterNotifications(
    List<NotificationModel> notifications,
    int index,
  ) {
    if (index == 0) return notifications;
    return notifications.where((notification) {
      if (index == 1) {
        return notification.type == NotificationType.orderStatus ||
            notification.type == NotificationType.order;
      }
      if (index == 2) {
        return notification.type == NotificationType.cartOffer ||
            notification.type == NotificationType.favoriteOffer ||
            notification.type == NotificationType.specialOffer;
      }
      if (index == 3) {
        return notification.type == NotificationType.lowStock ||
            notification.type == NotificationType.lowStockFavorite ||
            notification.type == NotificationType.limitedStock;
      }
      return true;
    }).toList();
  }

  // Compatibility helpers
  Future<void> getNotifications() async {
    add(const NotificationFetchRequested());
  }

  Future<void> loadMoreNotifications() async {
    add(const NotificationLoadMoreRequested());
  }

  void setSelectedIndex(int index) {
    add(NotificationFilterChanged(index));
  }

  void markAsReadLocally(int notificationId) {
    add(NotificationMarkReadRequested(notificationId));
  }

  bool isNotificationRead(int notificationId) =>
      _readNotificationIds.contains(notificationId);
}
