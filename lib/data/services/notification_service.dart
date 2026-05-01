import 'package:flutter/foundation.dart';

/// Notification model for displaying reminders and notifications
class AppNotification {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? message,
    NotificationType? type,
    DateTime? createdAt,
    bool? isRead,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }
}

/// Type of notification
enum NotificationType { reminder, achievement, alert, info }

/// Service to manage notifications and reminders
class NotificationService extends ChangeNotifier {
  final List<AppNotification> _notifications = [];

  /// Get unread notifications count
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  /// Get all notifications
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  /// Get unread notifications
  List<AppNotification> get unreadNotifications =>
      _notifications.where((n) => !n.isRead).toList();

  /// Add a new notification
  void addNotification({
    required String id,
    required String title,
    required String message,
    required NotificationType type,
  }) {
    final notification = AppNotification(
      id: id,
      title: title,
      message: message,
      type: type,
      createdAt: DateTime.now(),
    );
    _notifications.insert(0, notification);
    notifyListeners();
  }

  /// Mark notification as read
  void markAsRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index >= 0) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  /// Mark all as read
  void markAllAsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
    notifyListeners();
  }

  /// Remove notification by id
  void removeNotification(String id) {
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  /// Clear all notifications
  void clearAll() {
    _notifications.clear();
    notifyListeners();
  }

  /// Add a task reminder
  void addTaskReminder({
    required String taskId,
    required String taskTitle,
    required DateTime dueDate,
  }) {
    addNotification(
      id: 'task_${taskId}_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Task Reminder',
      message:
          'You have a task due: $taskTitle at ${dueDate.hour}:${dueDate.minute.toString().padLeft(2, '0')}',
      type: NotificationType.reminder,
    );
  }

  /// Add an achievement notification
  void addAchievementNotification({
    required String title,
    required String message,
  }) {
    addNotification(
      id: 'achievement_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      message: message,
      type: NotificationType.achievement,
    );
  }

  /// Add a study streak notification
  void addStudyStreakNotification({required int streakDays}) {
    addNotification(
      id: 'streak_${DateTime.now().millisecondsSinceEpoch}',
      title: '🔥 Study Streak',
      message: 'You are on a $streakDays day study streak! Keep it up!',
      type: NotificationType.achievement,
    );
  }

  /// Add completion notification
  void addCompletionNotification({required String taskTitle}) {
    addNotification(
      id: 'completion_${DateTime.now().millisecondsSinceEpoch}',
      title: '✅ Great Job!',
      message: 'You completed: $taskTitle',
      type: NotificationType.achievement,
    );
  }
}
