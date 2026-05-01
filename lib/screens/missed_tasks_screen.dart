import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ai_smart_study_planner/constants/app_colors.dart';
import 'package:ai_smart_study_planner/constants/app_routes.dart';
import 'package:ai_smart_study_planner/constants/app_strings.dart';
import 'package:ai_smart_study_planner/providers/user_data_provider.dart';
import 'package:ai_smart_study_planner/widgets/app_header.dart';
import 'package:ai_smart_study_planner/widgets/colorful_background.dart';
import 'package:ai_smart_study_planner/widgets/custom_bottom_nav.dart';
import 'package:ai_smart_study_planner/widgets/read_only_field_row.dart';
import 'package:ai_smart_study_planner/widgets/screen_title_bar.dart';

class MissedTasksScreen extends StatelessWidget {
  const MissedTasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userDataProvider = context.watch<UserDataProvider>();
    final missedTasks = userDataProvider.missedTasks;
    final subjectText = missedTasks.isEmpty
        ? AppStrings.placeholderDash
        : missedTasks.first.subject;
    final topicText = missedTasks.isEmpty
        ? AppStrings.placeholderDash
        : missedTasks.first.topic;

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
                        title: AppStrings.missedTasks,
                        onBack: () => Navigator.pop(context),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.borderSoft),
                        ),
                        child: Column(
                          children: [
                            ReadOnlyFieldRow(
                              label: AppStrings.subjectLabel,
                              value: subjectText,
                            ),
                            const SizedBox(height: 14),
                            ReadOnlyFieldRow(
                              label: AppStrings.topicLabel,
                              value: topicText,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 36),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.borderSoft),
                        ),
                        child: const Text(
                          AppStrings.redistributeAutomatically,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 14,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(AppStrings.tasksRedistributed),
                                ),
                              );
                              Navigator.pushNamed(context, AppRoutes.dashboard);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.success,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text(
                              AppStrings.yes,
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.danger,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text(
                              AppStrings.no,
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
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
}
