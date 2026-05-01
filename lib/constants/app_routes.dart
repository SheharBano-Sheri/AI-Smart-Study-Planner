import 'package:flutter/material.dart';
import 'package:ai_smart_study_planner/screens/splash_screen.dart';
import 'package:ai_smart_study_planner/screens/signup_screen.dart';
import 'package:ai_smart_study_planner/screens/login_screen.dart';
import 'package:ai_smart_study_planner/screens/dashboard_screen.dart';
import 'package:ai_smart_study_planner/screens/add_subject_screen.dart';
import 'package:ai_smart_study_planner/screens/study_plan_screen.dart';
import 'package:ai_smart_study_planner/screens/missed_tasks_screen.dart';
import 'package:ai_smart_study_planner/screens/performance_screen.dart';
import 'package:ai_smart_study_planner/screens/profile_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String signup = '/signup';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String addSubject = '/add_subject';
  static const String studyPlan = '/study_plan';
  static const String missedTasks = '/missed_tasks';
  static const String performance = '/performance';
  static const String profile = '/profile';

  static const Set<String> _publicRoutes = {splash, signup, login};

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final routeName = settings.name ?? splash;
    final target = switch (routeName) {
      splash => const SplashScreen(),
      signup => const SignupScreen(),
      login => const LoginScreen(),
      dashboard => const DashboardScreen(),
      addSubject => const AddSubjectScreen(),
      studyPlan => const StudyPlanScreen(),
      missedTasks => const MissedTasksScreen(),
      performance => const PerformanceScreen(),
      profile => const ProfileScreen(),
      _ => const LoginScreen(),
    };

    return MaterialPageRoute(
      settings: settings,
      builder: (context) => _RouteGuard(routeName: routeName, child: target),
    );
  }
}

class _RouteGuard extends StatelessWidget {
  const _RouteGuard({required this.child, required this.routeName});

  final Widget child;
  final String routeName;

  @override
  Widget build(BuildContext context) {
    // UI-only mode: always allow navigation
    return child;
  }
}
