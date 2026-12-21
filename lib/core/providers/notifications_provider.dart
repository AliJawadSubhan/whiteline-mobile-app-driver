// lib/providers/notifications_provider.dart
import 'package:flutter/material.dart';
import 'package:customerapp/core/api/notifications_api_service.dart';
import 'package:customerapp/models/notification/notification_models.dart';

enum NotificationsStatus { initial, loading, loaded, loadingMore, error }

class NotificationsProvider extends ChangeNotifier {
  final NotificationsApiService _apiService = NotificationsApiService();

  NotificationsStatus _status = NotificationsStatus.initial;
  String? _errorMessage;
  List<DriverNotification> _notifications = [];
  int _unreadCount = 0;
  int _total = 0;
  int _page = 1;
  bool _hasMore = true;

  // Getters
  NotificationsStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<DriverNotification> get notifications => _notifications;
  int get unreadCount => _unreadCount;
  int get total => _total;
  bool get hasMore => _hasMore;

  bool get isLoading =>
      _status == NotificationsStatus.loading && _notifications.isEmpty;
  bool get isLoadingMore => _status == NotificationsStatus.loadingMore;
  bool get isError =>
      _status == NotificationsStatus.error && _notifications.isEmpty;
  bool get isEmpty =>
      _status == NotificationsStatus.loaded && _notifications.isEmpty;

  // Load notifications
  Future<void> loadNotifications({bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      _hasMore = true;
      _status = NotificationsStatus.loading;
      notifyListeners();
    } else if (_status == NotificationsStatus.loadingMore || !_hasMore) {
      return;
    } else if (_notifications.isEmpty) {
      _status = NotificationsStatus.loading;
      notifyListeners();
    } else {
      _status = NotificationsStatus.loadingMore;
      notifyListeners();
    }

    try {
      final response = await _apiService.getNotifications(page: _page);

      if (_page == 1) {
        _notifications = response.items;
      } else {
        _notifications.addAll(response.items);
      }

      _total = response.total;
      _unreadCount = response.unread;
      _hasMore = response.hasMore;
      _page++;
      _status = NotificationsStatus.loaded;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _status = NotificationsStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // Load more (pagination)
  Future<void> loadMore() async {
    if (_hasMore && _status != NotificationsStatus.loadingMore) {
      await loadNotifications();
    }
  }

  // Refresh
  Future<void> refresh() async {
    await loadNotifications(refresh: true);
  }

  // Mark single notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      // Optimistic update
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index == -1) return;

      final notification = _notifications[index];
      if (notification.isRead) return;

      // Update locally first
      _notifications[index] = DriverNotification(
        id: notification.id,
        notificationType: notification.notificationType,
        title: notification.title,
        body: notification.body,
        data: notification.data,
        bookingId: notification.bookingId,
        isRead: true,
        createdAt: notification.createdAt,
      );
      _unreadCount = (_unreadCount - 1).clamp(0, _total);
      notifyListeners();

      // Call API
      await _apiService.markAsRead(notificationId);
    } catch (e) {
      // Revert on error
      await loadNotifications(refresh: true);
    }
  }

  // Mark all as read
  Future<void> markAllAsRead() async {
    try {
      // Optimistic update
      _notifications = _notifications.map((n) {
        return DriverNotification(
          id: n.id,
          notificationType: n.notificationType,
          title: n.title,
          body: n.body,
          data: n.data,
          bookingId: n.bookingId,
          isRead: true,
          createdAt: n.createdAt,
        );
      }).toList();
      // _unreadCount = 0;
      // notifyListeners();

      // Call API
      await _apiService.markAllAsRead();
    } catch (e) {
      // Revert on error
      await loadNotifications(refresh: true);
    }
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Reset
  void reset() {
    _status = NotificationsStatus.initial;
    _errorMessage = null;
    _notifications = [];
    _unreadCount = 0;
    _total = 0;
    _page = 1;
    _hasMore = true;
    notifyListeners();
  }
}
