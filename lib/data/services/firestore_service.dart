import 'package:ai_smart_study_planner/models/study_plan_model.dart';
import 'package:ai_smart_study_planner/models/subject_model.dart';
import 'package:ai_smart_study_planner/models/task_model.dart';

class FirestoreService {
  // Simple in-memory mock store keyed by uid
  final Map<String, Map<String, dynamic>> _profiles = {};
  final Map<String, List<Map<String, dynamic>>> _subjects = {};
  final Map<String, List<Map<String, dynamic>>> _tasks = {};
  final Map<String, List<Map<String, dynamic>>> _studyPlans = {};

  Future<void> createUserProfile({
    required String uid,
    required String email,
  }) async {
    _profiles[uid] = {
      'email': email,
      'displayName': email.split('@').first,
      'studyStreak': 0,
      'totalSubjects': 0,
    };
  }

  Future<void> updateUserDisplayName({
    required String uid,
    required String displayName,
  }) async {
    final p = _profiles[uid] ?? {};
    p['displayName'] = displayName.trim();
    _profiles[uid] = p;
  }

  Future<void> updateLastLogin({required String uid}) async {
    // no-op for mock
  }

  Future<Map<String, dynamic>?> getUserProfile({required String uid}) async {
    return _profiles[uid];
  }

  Future<List<SubjectModel>> getSubjects({required String uid}) async {
    final list = _subjects[uid] ?? [];
    return list
        .asMap()
        .entries
        .map((e) => SubjectModel.fromMap(e.value, e.key.toString()))
        .toList(growable: false);
  }

  Future<void> addSubject({
    required String uid,
    required String name,
    required String examDate,
    required String studyHolidays,
  }) async {
    final list = _subjects.putIfAbsent(uid, () => []);
    list.insert(0, {
      'name': name.trim(),
      'examDate': examDate.trim(),
      'studyHolidays': studyHolidays.trim(),
      'createdAt': DateTime.now().toIso8601String(),
    });
    _profiles[uid] = {...?_profiles[uid], 'totalSubjects': list.length};
  }

  Future<void> updateSubject({
    required String uid,
    required String subjectId,
    required String name,
    required String examDate,
    required String studyHolidays,
  }) async {
    final list = _subjects[uid];
    if (list == null) return;
    final idx = int.tryParse(subjectId) ?? -1;
    if (idx < 0 || idx >= list.length) return;
    list[idx] = {
      ...list[idx],
      'name': name.trim(),
      'examDate': examDate.trim(),
      'studyHolidays': studyHolidays.trim(),
    };
  }

  Future<void> deleteSubject({
    required String uid,
    required String subjectId,
  }) async {
    final list = _subjects[uid];
    if (list == null) return;
    final idx = int.tryParse(subjectId) ?? -1;
    if (idx < 0 || idx >= list.length) return;
    list.removeAt(idx);
    _profiles[uid] = {...?_profiles[uid], 'totalSubjects': list.length};
  }

  Future<List<TaskModel>> getTasks({required String uid}) async {
    final list = _tasks[uid] ?? [];
    return list
        .asMap()
        .entries
        .map((e) => TaskModel.fromMap(e.value, e.key.toString()))
        .toList(growable: false);
  }

  Future<void> addTask({
    required String uid,
    required String date,
    required String subject,
    required String topic,
  }) async {
    final list = _tasks.putIfAbsent(uid, () => []);
    list.insert(0, {
      'date': date.trim(),
      'subject': subject.trim(),
      'topic': topic.trim(),
      'isDone': false,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updateTask({
    required String uid,
    required String taskId,
    required String date,
    required String subject,
    required String topic,
  }) async {
    final list = _tasks[uid];
    if (list == null) return;
    final idx = int.tryParse(taskId) ?? -1;
    if (idx < 0 || idx >= list.length) return;
    list[idx] = {
      ...list[idx],
      'date': date.trim(),
      'subject': subject.trim(),
      'topic': topic.trim(),
    };
  }

  Future<void> updateTaskDone({
    required String uid,
    required String taskId,
    required bool isDone,
  }) async {
    final list = _tasks[uid];
    if (list == null) return;
    final idx = int.tryParse(taskId) ?? -1;
    if (idx < 0 || idx >= list.length) return;
    list[idx] = {...list[idx], 'isDone': isDone};
  }

  Future<void> deleteTask({required String uid, required String taskId}) async {
    final list = _tasks[uid];
    if (list == null) return;
    final idx = int.tryParse(taskId) ?? -1;
    if (idx < 0 || idx >= list.length) return;
    list.removeAt(idx);
  }

  Future<List<StudyPlanModel>> getStudyPlans({required String uid}) async {
    final list = _studyPlans[uid] ?? [];
    return list
        .asMap()
        .entries
        .map((e) => StudyPlanModel.fromMap(e.value, e.key.toString()))
        .toList(growable: false);
  }

  Future<void> addStudyPlan({
    required String uid,
    required String subjectName,
    required String examDate,
    required String studyHolidays,
  }) async {
    final list = _studyPlans.putIfAbsent(uid, () => []);
    list.insert(0, {
      'subjectName': subjectName.trim(),
      'examDate': examDate.trim(),
      'studyHolidays': studyHolidays.trim(),
      'generatedAt': DateTime.now().toIso8601String(),
    });
  }

  DateTime? _parseDateFromTask(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return null;
    final parts = rawDate.trim().split('/');
    if (parts.length != 3) return null;

    final day = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final year = int.tryParse(parts[2]);
    if (day == null || month == null || year == null) return null;

    try {
      return DateTime(year, month, day);
    } catch (_) {
      return null;
    }
  }
}
