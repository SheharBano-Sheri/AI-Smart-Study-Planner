import 'package:flutter/foundation.dart';
import 'package:ai_smart_study_planner/data/services/notification_service.dart';

/// Provider to manage notifications and reminders
class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();

  /// Get the notification service
  NotificationService get service => _notificationService;

  /// Get all notifications
  List<AppNotification> get notifications => _notificationService.notifications;

  /// Get unread notifications count
  int get unreadCount => _notificationService.unreadCount;

  /// Get unread notifications
  List<AppNotification> get unreadNotifications =>
      _notificationService.unreadNotifications;

  /// Initialize provider and listen to service changes
  NotificationProvider() {
    _notificationService.addListener(_onServiceChanged);
  }

  /// Called when notification service changes
  void _onServiceChanged() {
    notifyListeners();
  }

  /// Add a new notification
  void addNotification({
    required String id,
    required String title,
    required String message,
    required NotificationType type,
  }) {
    _notificationService.addNotification(
      id: id,
      title: title,
      message: message,
      type: type,
    );
  }

  /// Mark notification as read
  void markAsRead(String id) {
    _notificationService.markAsRead(id);
  }

  /// Mark all as read
  void markAllAsRead() {
    _notificationService.markAllAsRead();
  }

  /// Remove notification
  void removeNotification(String id) {
    _notificationService.removeNotification(id);
  }

  /// Clear all notifications
  void clearAll() {
    _notificationService.clearAll();
  }

  /// Add task reminder
  void addTaskReminder({
    required String taskId,
    required String taskTitle,
    required DateTime dueDate,
  }) {
    _notificationService.addTaskReminder(
      taskId: taskId,
      taskTitle: taskTitle,
      dueDate: dueDate,
    );
  }

  /// Add achievement notification
  void addAchievementNotification({
    required String title,
    required String message,
  }) {
    _notificationService.addAchievementNotification(
      title: title,
      message: message,
    );
  }

  /// Add study streak notification
  void addStudyStreakNotification({required int streakDays}) {
    _notificationService.addStudyStreakNotification(streakDays: streakDays);
  }

  /// Add completion notification
  void addCompletionNotification({required String taskTitle}) {
    _notificationService.addCompletionNotification(taskTitle: taskTitle);
  }

  @override
  void dispose() {
    _notificationService.removeListener(_onServiceChanged);
    _notificationService.dispose();
    super.dispose();
  }
}
