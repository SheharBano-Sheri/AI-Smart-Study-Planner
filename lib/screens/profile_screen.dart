import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ai_smart_study_planner/constants/app_colors.dart';
import 'package:ai_smart_study_planner/constants/app_routes.dart';
import 'package:ai_smart_study_planner/constants/app_strings.dart';
import 'package:ai_smart_study_planner/providers/auth_provider.dart';
import 'package:ai_smart_study_planner/providers/user_data_provider.dart';
import 'package:ai_smart_study_planner/providers/notification_provider.dart';
import 'package:ai_smart_study_planner/widgets/app_header.dart';
import 'package:ai_smart_study_planner/widgets/colorful_background.dart';
import 'package:ai_smart_study_planner/widgets/custom_bottom_nav.dart';
import 'package:ai_smart_study_planner/widgets/read_only_field_row.dart';
import 'package:ai_smart_study_planner/widgets/screen_title_bar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _lastStreakCount = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userDataProvider = context.read<UserDataProvider>();
    final studyStreak = userDataProvider.studyStreak;

    // Show achievement notification for streak milestones
    if (studyStreak > _lastStreakCount) {
      _lastStreakCount = studyStreak;

      if (studyStreak > 0 && studyStreak % 7 == 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.read<NotificationProvider>().addStudyStreakNotification(
            streakDays: studyStreak,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final profileEmail =
        authProvider.currentEmail ?? 'princess.student@mail.com';
    final profileName = authProvider.profileName;
    final showGirlyAvatar = authProvider.usesGirlyAvatar;
    final userDataProvider = context.watch<UserDataProvider>();
    final totalSubjects = userDataProvider.subjects.length;
    final studyStreak = userDataProvider.studyStreak;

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
                        title: AppStrings.profile,
                        onBack: () => Navigator.pop(context),
                        trailing: Container(
                          decoration: BoxDecoration(
                            color: AppColors.coralSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.logout_rounded,
                              size: 22,
                              color: AppColors.primary,
                            ),
                            onPressed: authProvider.isLoading
                                ? null
                                : () async {
                                    final shouldLogout = await showDialog<bool>(
                                      context: context,
                                      builder: (dialogContext) {
                                        return AlertDialog(
                                          title: const Text('Confirm Logout'),
                                          content: const Text(
                                            'Are you sure you want to logout?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(
                                                dialogContext,
                                                false,
                                              ),
                                              child: const Text(
                                                AppStrings.cancel,
                                              ),
                                            ),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.danger,
                                              ),
                                              onPressed: () => Navigator.pop(
                                                dialogContext,
                                                true,
                                              ),
                                              child: const Text('Logout'),
                                            ),
                                          ],
                                        );
                                      },
                                    );

                                    if (shouldLogout != true) return;

                                    await context
                                        .read<AuthProvider>()
                                        .signOut();
                                    if (!context.mounted) return;
                                    Navigator.pushNamedAndRemoveUntil(
                                      context,
                                      AppRoutes.login,
                                      (route) => false,
                                    );
                                  },
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Center(
                        child: Container(
                          width: 250,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFFFFFFF), Color(0xFFEFFAF7)],
                            ),
                            border: Border.all(color: AppColors.borderSoft),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _AnimeProfileAvatar(
                                size: 58,
                                isGirly: showGirlyAvatar,
                              ),
                              const SizedBox(width: 14),
                              Text(
                                profileName.isNotEmpty
                                    ? profileName
                                    : AppStrings.profile,
                                style: const TextStyle(
                                  fontSize: 24,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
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
                              label: AppStrings.name,
                              value: profileName,
                              labelWidth: 140,
                            ),
                            const SizedBox(height: 18),
                            ReadOnlyFieldRow(
                              label: AppStrings.email,
                              value: profileEmail,
                              labelWidth: 140,
                            ),
                            SizedBox(height: 18),
                            ReadOnlyFieldRow(
                              label: AppStrings.totalSubjects,
                              value: '$totalSubjects ${AppStrings.subjects}',
                              labelWidth: 140,
                            ),
                            SizedBox(height: 18),
                            ReadOnlyFieldRow(
                              label: AppStrings.studyStreak,
                              value: '$studyStreak ${AppStrings.days}',
                              labelWidth: 140,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 36),
                      Center(
                        child: SizedBox(
                          width: 220,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: authProvider.isLoading
                                ? null
                                : () async {
                                    final controller = TextEditingController(
                                      text: profileName,
                                    );

                                    final shouldSave = await showDialog<bool>(
                                      context: context,
                                      builder: (dialogContext) {
                                        return AlertDialog(
                                          title: const Text(
                                            'Edit Profile Name',
                                          ),
                                          content: TextField(
                                            controller: controller,
                                            decoration: const InputDecoration(
                                              hintText:
                                                  'Enter your display name',
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(
                                                dialogContext,
                                                false,
                                              ),
                                              child: const Text(
                                                AppStrings.cancel,
                                              ),
                                            ),
                                            ElevatedButton(
                                              onPressed: () => Navigator.pop(
                                                dialogContext,
                                                true,
                                              ),
                                              child: const Text(
                                                AppStrings.save,
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    );

                                    if (shouldSave != true ||
                                        !context.mounted) {
                                      return;
                                    }

                                    final updated = await context
                                        .read<AuthProvider>()
                                        .updateDisplayName(
                                          displayName: controller.text.trim(),
                                        );

                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          updated
                                              ? 'Profile updated successfully.'
                                              : (authProvider.errorMessage ??
                                                    'Could not update profile.'),
                                        ),
                                      ),
                                    );
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.surface,
                              foregroundColor: AppColors.primaryDark,
                              side: const BorderSide(
                                color: AppColors.borderSoft,
                              ),
                            ),
                            label: const Text(
                              'Edit Profile',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 2),
    );
  }
}

class _AnimeProfileAvatar extends StatelessWidget {
  const _AnimeProfileAvatar({required this.size, required this.isGirly});

  final double size;
  final bool isGirly;

  @override
  Widget build(BuildContext context) {
    final hairColor = isGirly
        ? const Color(0xFF7B5BF5)
        : const Color(0xFF5561B8);
    final shirtColor = isGirly
        ? const Color(0xFFFFB6D8)
        : const Color(0xFF9CC6FF);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF2EEFF)],
        ),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: ClipOval(
        child: Stack(
          children: [
            Positioned(
              left: size * 0.2,
              right: size * 0.2,
              top: size * 0.22,
              child: Container(
                height: size * 0.36,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE2CC),
                  borderRadius: BorderRadius.circular(size),
                ),
              ),
            ),
            Positioned(
              left: size * 0.15,
              right: size * 0.15,
              top: size * 0.08,
              child: Container(
                height: size * 0.26,
                decoration: BoxDecoration(
                  color: hairColor,
                  borderRadius: BorderRadius.circular(size),
                ),
              ),
            ),
            if (isGirly)
              Positioned(
                left: size * 0.06,
                top: size * 0.16,
                child: Container(
                  width: size * 0.12,
                  height: size * 0.22,
                  decoration: BoxDecoration(
                    color: hairColor,
                    borderRadius: BorderRadius.circular(size),
                  ),
                ),
              ),
            if (isGirly)
              Positioned(
                right: size * 0.06,
                top: size * 0.16,
                child: Container(
                  width: size * 0.12,
                  height: size * 0.22,
                  decoration: BoxDecoration(
                    color: hairColor,
                    borderRadius: BorderRadius.circular(size),
                  ),
                ),
              ),
            if (isGirly)
              Positioned(
                right: size * 0.04,
                top: size * 0.05,
                child: Container(
                  width: size * 0.1,
                  height: size * 0.1,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8A6C8),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            Positioned(
              left: size * 0.34,
              top: size * 0.33,
              child: _AvatarEye(size: size),
            ),
            Positioned(
              right: size * 0.34,
              top: size * 0.33,
              child: _AvatarEye(size: size),
            ),
            Positioned(
              left: size * 0.36,
              right: size * 0.36,
              top: size * 0.48,
              child: Container(
                height: size * 0.06,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: const Color(0xFF2F3148),
                      width: size * 0.03,
                    ),
                  ),
                  borderRadius: BorderRadius.circular(size),
                ),
              ),
            ),
            Positioned(
              left: size * 0.24,
              right: size * 0.24,
              bottom: -size * 0.04,
              child: Container(
                height: size * 0.24,
                decoration: BoxDecoration(
                  color: shirtColor,
                  borderRadius: BorderRadius.circular(size),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarEye extends StatelessWidget {
  const _AvatarEye({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size * 0.08,
      height: size * 0.1,
      decoration: const BoxDecoration(
        color: Color(0xFF1F2333),
        shape: BoxShape.circle,
      ),
      child: Align(
        alignment: const Alignment(-0.2, -0.2),
        child: Container(
          width: size * 0.018,
          height: size * 0.018,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
