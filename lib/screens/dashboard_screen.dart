import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ai_smart_study_planner/constants/app_colors.dart';
import 'package:ai_smart_study_planner/constants/app_routes.dart';
import 'package:ai_smart_study_planner/constants/app_strings.dart';
import 'package:ai_smart_study_planner/providers/user_data_provider.dart';
import 'package:ai_smart_study_planner/providers/notification_provider.dart';
import 'package:ai_smart_study_planner/data/services/notification_service.dart';
import 'package:ai_smart_study_planner/widgets/app_header.dart';
import 'package:ai_smart_study_planner/widgets/colorful_background.dart';
import 'package:ai_smart_study_planner/widgets/custom_bottom_nav.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _didShowInitialReminder = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didShowInitialReminder) {
      _didShowInitialReminder = true;
      _showPendingTasksReminder();
    }
  }

  void _showPendingTasksReminder() {
    final userDataProvider = context.read<UserDataProvider>();
    final missedTasks = userDataProvider.missedTasks;

    if (missedTasks.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<NotificationProvider>().addNotification(
          id: 'dashboard_reminder_${DateTime.now().millisecondsSinceEpoch}',
          title: '📋 Pending Tasks',
          message:
              'You have ${missedTasks.length} pending task(s) to complete!',
          type: NotificationType.reminder,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final userDataProvider = context.watch<UserDataProvider>();
    final tasks = userDataProvider.tasks;
    final completedCount = tasks.where((task) => task.isDone).length;
    final progress = tasks.isEmpty ? 0.0 : completedCount / tasks.length;
    final todaysTasks = tasks.take(3).toList(growable: false);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ColorfulBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AppHeader(
                        logoRadius: 24,
                        logoFontSize: 12,
                        titleFontSize: 22,
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.coral, AppColors.primarySoft],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x2AF06D8F),
                              blurRadius: 24,
                              offset: Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Text(
                          AppStrings.examCountdown,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.borderSoft),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  AppStrings.overallProgress,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                                const Spacer(),
                                _ProgressPill(
                                  text: '${(progress * 100).round()}%',
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            TweenAnimationBuilder<double>(
                              duration: const Duration(milliseconds: 950),
                              curve: Curves.easeOutCubic,
                              tween: Tween<double>(begin: 0, end: progress),
                              builder: (context, value, _) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: LinearProgressIndicator(
                                    value: value,
                                    minHeight: 14,
                                    backgroundColor: AppColors.progressTrack,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          AppColors.success,
                                        ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        AppStrings.todaysTask,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (todaysTasks.isEmpty)
                        _buildTaskItem('No tasks yet. Add your first task.')
                      else
                        ...todaysTasks.map((task) {
                          final status = task.isDone ? 'Done' : 'Pending';
                          return _buildTaskItem(
                            '${task.subject} - ${task.topic} ($status)',
                          );
                        }),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.addSubject,
                            ),
                            child: const Text(AppStrings.addSubject),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.studyPlan,
                            ),
                            child: const Text(AppStrings.studyPlan),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pushNamed(
                              context,
                              AppRoutes.missedTasks,
                            ),
                            child: const Text(AppStrings.missedTasks),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 0),
    );
  }

  Widget _buildTaskItem(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressPill extends StatelessWidget {
  const _ProgressPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.coralSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.primaryDark,
        ),
      ),
    );
  }
}
