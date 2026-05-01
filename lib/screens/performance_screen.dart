import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ai_smart_study_planner/constants/app_colors.dart';
import 'package:ai_smart_study_planner/constants/app_strings.dart';
import 'package:ai_smart_study_planner/providers/user_data_provider.dart';
import 'package:ai_smart_study_planner/providers/notification_provider.dart';
import 'package:ai_smart_study_planner/widgets/app_header.dart';
import 'package:ai_smart_study_planner/widgets/colorful_background.dart';
import 'package:ai_smart_study_planner/widgets/custom_bottom_nav.dart';
import 'package:ai_smart_study_planner/widgets/screen_title_bar.dart';

class PerformanceScreen extends StatefulWidget {
  const PerformanceScreen({super.key});

  @override
  State<PerformanceScreen> createState() => _PerformanceScreenState();
}

class _PerformanceScreenState extends State<PerformanceScreen> {
  double _lastCompletion = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userDataProvider = context.read<UserDataProvider>();
    final tasks = userDataProvider.tasks;
    final completedCount = tasks.where((task) => task.isDone).length;
    final completion = tasks.isEmpty ? 0.0 : completedCount / tasks.length;

    // Check for achievement milestones
    if (completion > _lastCompletion) {
      _lastCompletion = completion;

      // 100% completion achievement
      if (completion >= 1.0 && _lastCompletion >= 1.0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.read<NotificationProvider>().addAchievementNotification(
            title: '🎉 Perfect Completion!',
            message: 'You completed all your tasks!',
          );
        });
      }
      // 75% completion achievement
      else if (completion >= 0.75 && completion < 1.0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.read<NotificationProvider>().addAchievementNotification(
            title: '⭐ Great Progress!',
            message: 'You reached 75% completion!',
          );
        });
      }
      // 50% completion achievement
      else if (completion >= 0.50 && completion < 0.75) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.read<NotificationProvider>().addAchievementNotification(
            title: '💪 Halfway There!',
            message: 'You reached 50% completion!',
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userDataProvider = context.watch<UserDataProvider>();
    final tasks = userDataProvider.tasks;
    final completedCount = tasks.where((task) => task.isDone).length;
    final completion = tasks.isEmpty ? 0.0 : completedCount / tasks.length;

    final weakSubjects = <String, int>{};
    for (final task in tasks.where((task) => !task.isDone)) {
      weakSubjects.update(
        task.subject,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }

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
                      const AppHeader(),
                      const SizedBox(height: 16),
                      ScreenTitleBar(
                        title: AppStrings.performance,
                        onBack: () => Navigator.pop(context),
                      ),
                      const SizedBox(height: 28),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 22),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.primary, AppColors.primarySoft],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x268E8FF5),
                              blurRadius: 20,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Text(
                              AppStrings.completionRate,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              '${(completion * 100).round()}%',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.borderSoft),
                        ),
                        child: TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 950),
                          curve: Curves.easeOutCubic,
                          tween: Tween<double>(begin: 0, end: completion),
                          builder: (context, value, _) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: LinearProgressIndicator(
                                value: value,
                                minHeight: 20,
                                backgroundColor: AppColors.progressTrack,
                                color: AppColors.accent,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        height: 170,
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  border: Border.all(
                                    color: AppColors.borderSoft,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Center(
                                  child: Text(
                                    weakSubjects.isEmpty
                                        ? AppStrings.weakSubjects
                                        : 'Weak Subjects\n${weakSubjects.length}',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.coralSoft,
                                  border: Border.all(
                                    color: AppColors.borderSoft,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Center(
                                  child: Text(
                                    AppStrings.motivationalQuote,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: AppColors.primaryDark,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 1),
    );
  }
}
