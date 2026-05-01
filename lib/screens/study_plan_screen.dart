import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ai_smart_study_planner/constants/app_colors.dart';
import 'package:ai_smart_study_planner/constants/app_strings.dart';
import 'package:ai_smart_study_planner/models/task_model.dart';
import 'package:ai_smart_study_planner/providers/user_data_provider.dart';
import 'package:ai_smart_study_planner/providers/notification_provider.dart';
import 'package:ai_smart_study_planner/widgets/app_header.dart';
import 'package:ai_smart_study_planner/widgets/colorful_background.dart';
import 'package:ai_smart_study_planner/widgets/custom_bottom_nav.dart';
import 'package:ai_smart_study_planner/widgets/screen_title_bar.dart';
import 'package:ai_smart_study_planner/widgets/study_plan_cell.dart';

class StudyPlanScreen extends StatefulWidget {
  const StudyPlanScreen({super.key});

  @override
  State<StudyPlanScreen> createState() => _StudyPlanScreenState();
}

class _StudyPlanScreenState extends State<StudyPlanScreen> {
  bool _didInitialLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitialLoad) return;
    _didInitialLoad = true;
    context.read<UserDataProvider>().refresh();
  }

  Future<void> _addTaskRow() async {
    final TextEditingController dateController = TextEditingController();
    final TextEditingController subjectController = TextEditingController();
    final TextEditingController topicController = TextEditingController();

    try {
      final bool? shouldSave = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.borderSoft),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      AppStrings.addTaskDetails,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: dateController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: AppStrings.date,
                        hintText: AppStrings.selectTaskDate,
                        suffixIcon: const Icon(Icons.calendar_today),
                      ),
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: dialogContext,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          dateController.text =
                              '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: subjectController,
                      decoration: InputDecoration(
                        labelText: AppStrings.subject,
                        hintText: AppStrings.enterSubject,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: topicController,
                      decoration: InputDecoration(
                        labelText: AppStrings.topic,
                        hintText: AppStrings.topicName,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primaryDark,
                              side: const BorderSide(
                                color: AppColors.borderSoft,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(AppStrings.cancel),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              if (dateController.text.trim().isEmpty ||
                                  subjectController.text.trim().isEmpty ||
                                  topicController.text.trim().isEmpty) {
                                // Show error after dialog is dismissed
                                Navigator.pop(
                                  dialogContext,
                                  null,
                                ); // null indicates validation error
                                return;
                              }
                              Navigator.pop(dialogContext, true);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(AppStrings.save),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );

      // Handle validation error after dialog is dismissed
      if (shouldSave == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text(AppStrings.pleaseFillAllFields)),
          );
        }
        return;
      }

      if (shouldSave != true) {
        return;
      }

      if (!mounted) {
        return;
      }

      final taskTitle =
          '${subjectController.text.trim()} - ${topicController.text.trim()}';
      final addTaskSuccess = await context.read<UserDataProvider>().addTask(
        date: dateController.text.trim(),
        subject: subjectController.text.trim(),
        topic: topicController.text.trim(),
      );

      // Add task reminder notification only if task was added successfully
      if (mounted && addTaskSuccess) {
        try {
          context.read<NotificationProvider>().addTaskReminder(
            taskId: DateTime.now().millisecondsSinceEpoch.toString(),
            taskTitle: taskTitle,
            dueDate: DateTime.now().add(const Duration(hours: 1)),
          );
        } catch (e) {
          // Silently fail notification - task was still added
          debugPrint('Notification error: $e');
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(AppStrings.taskAdded)));
      }
    } finally {
      dateController.dispose();
      subjectController.dispose();
      topicController.dispose();
    }
  }

  Future<void> _editTaskRow(TaskModel task) async {
    final dateController = TextEditingController(text: task.date);
    final subjectController = TextEditingController(text: task.subject);
    final topicController = TextEditingController(text: task.topic);

    try {
      final shouldSave = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Edit Task'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: dateController,
                    readOnly: true,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: dialogContext,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                      );
                      if (picked == null) return;
                      dateController.text =
                          '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
                    },
                    decoration: const InputDecoration(
                      labelText: AppStrings.date,
                      suffixIcon: Icon(Icons.calendar_today),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: subjectController,
                    decoration: const InputDecoration(
                      labelText: AppStrings.subject,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: topicController,
                    decoration: const InputDecoration(
                      labelText: AppStrings.topic,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text(AppStrings.cancel),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text(AppStrings.save),
              ),
            ],
          );
        },
      );

      if (shouldSave != true || !mounted) return;

      final provider = context.read<UserDataProvider>();
      final updated = await provider.updateTask(
        taskId: task.id,
        date: dateController.text.trim(),
        subject: subjectController.text.trim(),
        topic: topicController.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated
                ? 'Task updated.'
                : (provider.errorMessage ?? 'Could not update task.'),
          ),
        ),
      );
    } finally {
      dateController.dispose();
      subjectController.dispose();
      topicController.dispose();
    }
  }

  Future<void> _deleteTaskRow(TaskModel task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Task'),
          content: Text('Delete ${task.subject} - ${task.topic}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final provider = context.read<UserDataProvider>();
    final deleted = await provider.deleteTask(taskId: task.id);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted
              ? 'Task deleted.'
              : (provider.errorMessage ?? 'Could not delete task.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userDataProvider = context.watch<UserDataProvider>();
    final tasks = userDataProvider.tasks;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ColorfulBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Fixed header section
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AppHeader(),
                    const SizedBox(height: 16),
                    ScreenTitleBar(
                      title: AppStrings.studyPlan,
                      onBack: () => Navigator.pop(context),
                      trailing: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _addTaskRow,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.coralSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.add_circle_outline,
                                color: AppColors.accent,
                              ),
                              SizedBox(height: 2),
                              Text(
                                AppStrings.addTask,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Scrollable task list
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.borderSoft),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Row(
                            children: const [
                              Expanded(
                                flex: 1,
                                child: Text(
                                  AppStrings.date,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              SizedBox(width: 4),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  AppStrings.subject,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              SizedBox(width: 4),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  AppStrings.topic,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              SizedBox(width: 4),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  AppStrings.done,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              SizedBox(width: 4),
                              Expanded(
                                flex: 1,
                                child: Text(
                                  'Edit',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(color: AppColors.borderSoft),
                          ...List.generate(tasks.length, (index) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    flex: 1,
                                    child: StudyPlanCell(
                                      text: tasks[index].date,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    flex: 1,
                                    child: StudyPlanCell(
                                      text: tasks[index].subject,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    flex: 1,
                                    child: StudyPlanCell(
                                      text: tasks[index].topic,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    flex: 1,
                                    child: Center(
                                      child: Checkbox(
                                        value: tasks[index].isDone,
                                        onChanged: userDataProvider.isLoading
                                            ? null
                                            : (val) async {
                                                await context
                                                    .read<UserDataProvider>()
                                                    .updateTaskDone(
                                                      taskId: tasks[index].id,
                                                      isDone: val ?? false,
                                                    ); // Add completion notification
                                                if (val == true && mounted) {
                                                  context
                                                      .read<
                                                        NotificationProvider
                                                      >()
                                                      .addCompletionNotification(
                                                        taskTitle:
                                                            '${tasks[index].subject} - ${tasks[index].topic}',
                                                      );
                                                }
                                              },
                                        activeColor: AppColors.primary,
                                        side: const BorderSide(
                                          color: AppColors.borderSoft,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    flex: 1,
                                    child: Center(
                                      child: PopupMenuButton<String>(
                                        onSelected: (value) {
                                          if (value == 'edit') {
                                            _editTaskRow(tasks[index]);
                                            return;
                                          }
                                          if (value == 'delete') {
                                            _deleteTaskRow(tasks[index]);
                                          }
                                        },
                                        itemBuilder: (context) => const [
                                          PopupMenuItem(
                                            value: 'edit',
                                            child: Text('Edit'),
                                          ),
                                          PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Delete'),
                                          ),
                                        ],
                                        child: const Icon(
                                          Icons.more_horiz,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Fixed button at bottom
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton(
                      onPressed: userDataProvider.isLoading
                          ? null
                          : () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    AppStrings.selectedTasksMarkedAsDone,
                                  ),
                                ),
                              );
                            },
                      child: const Text(
                        AppStrings.markSelectedAsDone,
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNav(currentIndex: 0),
    );
  }
}
