import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ai_smart_study_planner/constants/app_colors.dart';
import 'package:ai_smart_study_planner/constants/app_routes.dart';
import 'package:ai_smart_study_planner/constants/app_strings.dart';
import 'package:ai_smart_study_planner/models/subject_model.dart';
import 'package:ai_smart_study_planner/providers/user_data_provider.dart';
import 'package:ai_smart_study_planner/widgets/app_header.dart';
import 'package:ai_smart_study_planner/widgets/colorful_background.dart';
import 'package:ai_smart_study_planner/widgets/custom_bottom_nav.dart';
import 'package:ai_smart_study_planner/widgets/labeled_input_row.dart';
import 'package:ai_smart_study_planner/widgets/screen_title_bar.dart';

class AddSubjectScreen extends StatefulWidget {
  const AddSubjectScreen({super.key});

  @override
  State<AddSubjectScreen> createState() => _AddSubjectScreenState();
}

class _AddSubjectScreenState extends State<AddSubjectScreen> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _examDateController = TextEditingController();
  final TextEditingController _holidaysController = TextEditingController();
  bool _didInitialLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitialLoad) return;
    _didInitialLoad = true;
    context.read<UserDataProvider>().refresh();
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _examDateController.dispose();
    _holidaysController.dispose();
    super.dispose();
  }

  Future<void> _pickExamDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked == null) return;

    _examDateController.text =
        '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
  }

  Future<void> _generateStudyPlan() async {
    final subject = _subjectController.text.trim();
    final examDate = _examDateController.text.trim();
    final holidays = _holidaysController.text.trim();

    if (subject.isEmpty || examDate.isEmpty || holidays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.pleaseFillAllFields)),
      );
      return;
    }

    final userDataProvider = context.read<UserDataProvider>();
    final subjectCreated = await userDataProvider.addSubject(
      name: subject,
      examDate: examDate,
      studyHolidays: holidays,
    );

    if (!mounted) return;
    if (!subjectCreated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            userDataProvider.errorMessage ??
                'Could not save subject right now.',
          ),
        ),
      );
      return;
    }

    await userDataProvider.createStudyPlan(
      subjectName: subject,
      examDate: examDate,
      studyHolidays: holidays,
    );

    _subjectController.clear();
    _examDateController.clear();
    _holidaysController.clear();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.studyPlanGenerated)),
    );
    Navigator.pushNamed(context, AppRoutes.studyPlan);
  }

  Future<void> _editSubject(SubjectModel subject) async {
    final nameController = TextEditingController(text: subject.name);
    final examDateController = TextEditingController(text: subject.examDate);
    final holidaysController = TextEditingController(
      text: subject.studyHolidays,
    );

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Subject'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Subject Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: examDateController,
                  readOnly: true,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: dialogContext,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 3650),
                      ),
                      lastDate: DateTime.now().add(const Duration(days: 3650)),
                    );
                    if (picked == null) return;
                    examDateController.text =
                        '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
                  },
                  decoration: const InputDecoration(
                    labelText: 'Exam Date',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: holidaysController,
                  decoration: const InputDecoration(
                    labelText: 'Study Holidays',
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
    final updated = await provider.updateSubject(
      subjectId: subject.id,
      name: nameController.text.trim(),
      examDate: examDateController.text.trim(),
      studyHolidays: holidaysController.text.trim(),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated
              ? 'Subject updated.'
              : (provider.errorMessage ?? 'Could not update subject.'),
        ),
      ),
    );
  }

  Future<void> _deleteSubject(SubjectModel subject) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Subject'),
          content: Text('Delete ${subject.name}?'),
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
    final deleted = await provider.deleteSubject(subjectId: subject.id);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted
              ? 'Subject deleted.'
              : (provider.errorMessage ?? 'Could not delete subject.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userDataProvider = context.watch<UserDataProvider>();
    final subjects = userDataProvider.subjects;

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
                        title: AppStrings.addSubject,
                        onBack: () => Navigator.pop(context),
                      ),
                      const SizedBox(height: 28),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.borderSoft),
                        ),
                        child: Column(
                          children: [
                            LabeledInputRow(
                              label: AppStrings.subjectNameLabel,
                              hint: AppStrings.enterSubject,
                              controller: _subjectController,
                              enabled: !userDataProvider.isLoading,
                            ),
                            const SizedBox(height: 14),
                            LabeledInputRow(
                              label: AppStrings.examDateLabel,
                              hint: AppStrings.selectDate,
                              controller: _examDateController,
                              readOnly: true,
                              enabled: !userDataProvider.isLoading,
                              suffixIcon: const Icon(Icons.calendar_today),
                              onTap: _pickExamDate,
                            ),
                            const SizedBox(height: 14),
                            LabeledInputRow(
                              label: AppStrings.studyHolidaysLabel,
                              hint: AppStrings.enterHolidays,
                              controller: _holidaysController,
                              enabled: !userDataProvider.isLoading,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          foregroundColor: Colors.black87,
                        ),
                        onPressed: userDataProvider.isLoading
                            ? null
                            : () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      AppStrings.syllabusPdfUploaded,
                                    ),
                                  ),
                                );
                              },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.upload_file_outlined),
                            SizedBox(width: 8),
                            Text(
                              AppStrings.uploadPdf,
                              style: TextStyle(fontSize: 17),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: userDataProvider.isLoading
                            ? null
                            : _generateStudyPlan,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_awesome_outlined),
                            SizedBox(width: 8),
                            Text(
                              AppStrings.generateStudyPlan,
                              style: TextStyle(fontSize: 17),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      if (subjects.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.borderSoft),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Saved Subjects',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 10),
                              ...subjects.map((subject) {
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.borderSoft,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: ListTile(
                                    title: Text(subject.name),
                                    subtitle: Text(
                                      'Exam: ${subject.examDate} | Holidays: ${subject.studyHolidays}',
                                    ),
                                    trailing: Wrap(
                                      spacing: 4,
                                      children: [
                                        IconButton(
                                          onPressed: userDataProvider.isLoading
                                              ? null
                                              : () => _editSubject(subject),
                                          icon: const Icon(Icons.edit_outlined),
                                        ),
                                        IconButton(
                                          onPressed: userDataProvider.isLoading
                                              ? null
                                              : () => _deleteSubject(subject),
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: AppColors.danger,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),
                            ],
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
      bottomNavigationBar: const CustomBottomNav(currentIndex: 0),
    );
  }
}
