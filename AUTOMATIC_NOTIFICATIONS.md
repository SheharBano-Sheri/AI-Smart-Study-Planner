# Automatic Notifications Integration Guide

## Overview

Notifications are now **fully integrated** into your app! They will be triggered automatically when certain events happen.

## 📍 Where Notifications Are Triggered

### 1. **Task Completion** ✅
**Location:** `lib/screens/study_plan_screen.dart`
- **When:** User marks a task as complete (checks the checkbox)
- **Notification Type:** Achievement
- **Message:** "✅ Great Job! You completed: [Task Name]"

```
Task Completion Flow:
User checks checkbox → updateTaskDone() called → Completion notification sent
```

### 2. **New Task Added** 📝
**Location:** `lib/screens/study_plan_screen.dart`
- **When:** User adds a new task
- **Notification Type:** Reminder
- **Message:** "You have a task due: [Subject - Topic]"

```
Task Addition Flow:
User fills form → addTask() → Task reminder notification sent
```

### 3. **Completion Milestones** 🎯
**Location:** `lib/screens/performance_screen.dart`
- **When:** Overall task completion reaches certain percentages
- **Milestones:**
  - 50%: "💪 Halfway There! You reached 50% completion!"
  - 75%: "⭐ Great Progress! You reached 75% completion!"
  - 100%: "🎉 Perfect Completion! You completed all your tasks!"

```
Performance Tracking Flow:
User completes tasks → Completion % calculated → Achievement shown if milestone reached
```

### 4. **Study Streak Achievements** 🔥
**Location:** `lib/screens/profile_screen.dart`
- **When:** Study streak reaches multiples of 7 days (7, 14, 21, etc.)
- **Notification Type:** Achievement
- **Message:** "🔥 Study Streak - You are on a [N] day study streak! Keep it up!"

```
Streak Tracking Flow:
Profile loaded → Streak checked → Achievement notification if streak is multiple of 7
```

### 5. **Pending Tasks Reminder** 📋
**Location:** `lib/screens/dashboard_screen.dart`
- **When:** Dashboard loads and there are incomplete tasks
- **Notification Type:** Reminder
- **Message:** "📋 Pending Tasks - You have [N] pending task(s) to complete!"

```
Dashboard Loading Flow:
Dashboard opens → Check pending tasks → Reminder notification shown
```

## 🔔 Accessing Notifications

### Via Header Icon
- Click the **notification bell icon** in the app header on any screen
- Opens the full notifications panel
- Badge shows unread count

### Via Code (If Needed)
```dart
// Get notification provider
final provider = context.read<NotificationProvider>();

// Check unread count
int unreadCount = provider.unreadCount;

// Get all notifications
List<AppNotification> all = provider.notifications;

// Listen for changes
Consumer<NotificationProvider>(
  builder: (context, provider, _) {
    return Text('Unread: ${provider.unreadCount}');
  },
)
```

## 📱 Notification Features

✅ **Auto-triggered** - No manual code needed for main events
✅ **Type-based icons** - Different icons for different notification types
✅ **Badge count** - Shows unread count on bell icon
✅ **Swipe to dismiss** - Dismissible with swipe gesture
✅ **Mark as read** - Click to mark individual notifications as read
✅ **Clear all** - Clear all notifications at once
✅ **Empty state** - Shows friendly message when no notifications

## 🎨 Notification Types & Colors

| Type | Color | Use Case |
|------|-------|----------|
| **reminder** | Blue | Task reminders, pending tasks |
| **achievement** | Gold | Milestones, streaks, completions |
| **alert** | Red | Important alerts |
| **info** | Purple | General information |

## 🚀 Flow Diagrams

### Task Completion Flow
```
StudyPlanScreen
    ↓
  User checks checkbox
    ↓
  updateTaskDone() called
    ↓
  Task marked as done
    ↓
  addCompletionNotification() triggered
    ↓
  Notification appears in list
    ↓
  Badge count updates
```

### Achievement Detection Flow
```
PerformanceScreen loads
    ↓
  Calculate completion %
    ↓
  Check if milestone reached (50%, 75%, 100%)
    ↓
  IF milestone reached:
    ↓
  addAchievementNotification() triggered
    ↓
  Notification sent
```

### Study Streak Flow
```
ProfileScreen loads
    ↓
  Read study streak value
    ↓
  Check if streak % 7 == 0
    ↓
  IF true:
    ↓
  addStudyStreakNotification() triggered
    ↓
  Achievement notification sent
```

## 📊 Current Automatic Integrations

| Feature | File | Trigger | Type |
|---------|------|---------|------|
| Task Completion | study_plan_screen.dart:445 | Checkbox checked | Achievement |
| Task Reminder | study_plan_screen.dart:155 | Task added | Reminder |
| Completion 50% | performance_screen.dart:45 | Completion reaches 50% | Achievement |
| Completion 75% | performance_screen.dart:51 | Completion reaches 75% | Achievement |
| Completion 100% | performance_screen.dart:39 | All tasks done | Achievement |
| Study Streak | profile_screen.dart:30 | Streak % 7 == 0 | Achievement |
| Pending Tasks | dashboard_screen.dart:23 | Dashboard loads | Reminder |

## 🔧 Testing Automatic Notifications

### Test Task Completion
1. Go to Study Plan screen
2. Add a new task (should see reminder notification)
3. Check the task checkbox (should see completion notification)
4. Repeat until 50%, 75%, 100% to see achievement milestones

### Test Study Streak
1. Go to Profile screen
2. If study streak is 7, 14, 21, etc., achievement notification will show

### Test Dashboard Reminder
1. Go to Dashboard screen
2. If there are pending tasks, reminder notification will appear

## 💡 Tips

- Notifications are **persistent** in memory during app session
- They update in **real-time** as you interact with the app
- Badge count on bell icon updates **automatically**
- All notifications are **dismissible** with swipe
- Notifications show **time-based information** (due times for reminders)

## 🚀 Future Enhancements

To add more automatic notifications, follow this pattern:

1. **Identify the event** (e.g., "User achieves 100 completed tasks")
2. **Find the right screen/provider** where this happens
3. **Add the notification call:**
   ```dart
   context.read<NotificationProvider>().addNotification(
     id: 'unique_id',
     title: 'Title',
     message: 'Message',
     type: NotificationType.achievement,
   );
   ```
4. **Use `addPostFrameCallback` or direct call** depending on widget type

---

**Everything is set up! Notifications will now automatically appear as users interact with your app.** 🎉
