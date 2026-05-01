# Notifications and Reminders System

## Overview

The AI Smart Study Planner includes a comprehensive notifications and reminders system. It allows you to:
- Send task reminders
- Show achievement notifications
- Display study streak milestones
- Create custom notifications
- Mark notifications as read/unread
- Clear notifications

## Components

### Service Layer
- **NotificationService** (`lib/data/services/notification_service.dart`)
  - Core service that manages notifications
  - Handles adding, removing, and updating notifications
  - Provides convenience methods for specific notification types

### Provider Layer
- **NotificationProvider** (`lib/providers/notification_provider.dart`)
  - State management wrapper around NotificationService
  - Provides reactive updates to UI components
  - Integrates with the Provider pattern used throughout the app

### Widget Layer
- **NotificationCard** (`lib/widgets/notification_card.dart`)
  - Displays a single notification in a card format
  - Shows notification type icon and unread indicator
  - Supports dismissal with swipe gesture
  
- **NotificationBadge** (`lib/widgets/notification_badge.dart`)
  - Shows unread notification count as a red badge
  - Positioned absolutely for overlay on icons
  
- **NotificationList** (`lib/widgets/notification_list.dart`)
  - Displays a scrollable list of notifications
  - Can show all or only unread notifications
  - Includes header with "Mark all as read" option
  
- **NotificationsPanel** (`lib/widgets/notifications_panel.dart`)
  - Full screen notifications view
  - Can be shown as a modal or standalone screen
  - Includes clear all functionality

### Integration in Header
- **AppHeader** has been updated to include notification button
- Shows notification badge with unread count
- Opens notifications panel when tapped

## Usage Examples

### 1. Add a Task Reminder
```dart
final notificationProvider = context.read<NotificationProvider>();

notificationProvider.addTaskReminder(
  taskId: 'task_123',
  taskTitle: 'Complete Chapter 5',
  dueDate: DateTime.now().add(Duration(hours: 2)),
);
```

### 2. Add Achievement Notification
```dart
notificationProvider.addAchievementNotification(
  title: 'Milestone Reached!',
  message: 'You completed 5 tasks today!',
);
```

### 3. Add Study Streak Notification
```dart
notificationProvider.addStudyStreakNotification(
  streakDays: 7,
);
```

### 4. Add Task Completion Notification
```dart
notificationProvider.addCompletionNotification(
  taskTitle: 'Review Mathematics',
);
```

### 5. Custom Notification
```dart
notificationProvider.addNotification(
  id: 'custom_001',
  title: 'Custom Title',
  message: 'Custom message content',
  type: NotificationType.info,
);
```

### 6. Listen to Notifications
```dart
Consumer<NotificationProvider>(
  builder: (context, provider, _) {
    return Text('Unread: ${provider.unreadCount}');
  },
)
```

## Notification Types

- **reminder**: For task reminders (Blue color)
- **achievement**: For achievements and milestones (Gold color)
- **alert**: For important alerts (Red color)
- **info**: For information messages (Purple color)

## Widget Organization

All notification-related widgets are organized in `lib/widgets/`:
- `notification_card.dart` - Single notification display
- `notification_badge.dart` - Unread count badge
- `notification_list.dart` - Notification list
- `notifications_panel.dart` - Full notifications view
- `app_header.dart` - Updated with notification button

## Features

✅ Smiley Face Logo - Already implemented in AppLogo widget
✅ Responsive Splash Screen - Fixed for mobile screens
✅ Notifications System - Complete with service, provider, and widgets
✅ Reminders Integration - Task reminders and achievements
✅ Organized Widget Structure - All widgets in lib/widgets folder

## Accessing Notifications

### From Header (Automatic)
The AppHeader widget automatically shows the notification badge and button on all screens using it (Dashboard, etc.)

### Programmatic Access
```dart
// Get notification provider
final provider = context.read<NotificationProvider>();

// Get all notifications
List<AppNotification> all = provider.notifications;

// Get unread notifications
List<AppNotification> unread = provider.unreadNotifications;

// Get unread count
int count = provider.unreadCount;

// Mark as read
provider.markAsRead('notification_id');

// Mark all as read
provider.markAllAsRead();

// Remove notification
provider.removeNotification('notification_id');

// Clear all notifications
provider.clearAll();
```

## Testing the System

1. Navigate to Dashboard screen
2. Click the notification bell icon in the header
3. Notifications panel will open showing all notifications
4. Add a notification using the example code above
5. Watch the badge count update automatically
6. Swipe to dismiss or tap to mark as read

## Next Steps

To fully integrate notifications:
1. Add notification triggers in task completion logic
2. Set up scheduled reminders for task due dates
3. Add notifications for achievement milestones
4. Create notification history/persistence in Firestore
