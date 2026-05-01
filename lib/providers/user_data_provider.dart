import 'package:ai_smart_study_planner/data/services/firestore_service.dart';
import 'package:ai_smart_study_planner/models/study_plan_model.dart';
import 'package:ai_smart_study_planner/models/subject_model.dart';
import 'package:ai_smart_study_planner/models/task_model.dart';
import 'package:flutter/foundation.dart';

class UserDataProvider extends ChangeNotifier {
  UserDataProvider({FirestoreService? firestoreService})
    : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  String? _uid;
  bool _isLoading = false;
  String? _errorMessage;
  int _studyStreak = 0;

  List<SubjectModel> _subjects = const [];
  List<TaskModel> _tasks = const [];
  List<StudyPlanModel> _studyPlans = const [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get studyStreak => _studyStreak;
  List<SubjectModel> get subjects => _subjects;
  List<TaskModel> get tasks => _tasks;
  List<StudyPlanModel> get studyPlans => _studyPlans;

  List<TaskModel> get missedTasks =>
      _tasks.where((task) => !task.isDone).toList(growable: false);

  Future<void> bindUser(String? uid) async {
    if (_uid == uid) return;
    _uid = uid;

    if (uid == null || uid.isEmpty) {
      _subjects = const [];
      _tasks = const [];
      _studyPlans = const [];
      _studyStreak = 0;
      _errorMessage = null;
      notifyListeners();
      return;
    }

    await refresh();
  }

  Future<void> refresh() async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return;

    _setLoading(true);
    _errorMessage = null;
    try {
      _subjects = await _firestoreService.getSubjects(uid: uid);
      _tasks = await _firestoreService.getTasks(uid: uid);
      _studyPlans = await _firestoreService.getStudyPlans(uid: uid);
      final profile = await _firestoreService.getUserProfile(uid: uid);
      _studyStreak = (profile?['studyStreak'] as num?)?.toInt() ?? 0;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addSubject({
    required String name,
    required String examDate,
    required String studyHolidays,
  }) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return false;

    _setLoading(true);
    _errorMessage = null;
    try {
      await _firestoreService.addSubject(
        uid: uid,
        name: name,
        examDate: examDate,
        studyHolidays: studyHolidays,
      );
      await refresh();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addTask({
    required String date,
    required String subject,
    required String topic,
  }) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return false;

    _setLoading(true);
    _errorMessage = null;
    try {
      await _firestoreService.addTask(
        uid: uid,
        date: date,
        subject: subject,
        topic: topic,
      );
      await refresh();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateSubject({
    required String subjectId,
    required String name,
    required String examDate,
    required String studyHolidays,
  }) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return false;

    _setLoading(true);
    _errorMessage = null;
    try {
      await _firestoreService.updateSubject(
        uid: uid,
        subjectId: subjectId,
        name: name,
        examDate: examDate,
        studyHolidays: studyHolidays,
      );
      await refresh();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteSubject({required String subjectId}) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return false;

    _setLoading(true);
    _errorMessage = null;
    try {
      await _firestoreService.deleteSubject(uid: uid, subjectId: subjectId);
      await refresh();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateTask({
    required String taskId,
    required String date,
    required String subject,
    required String topic,
  }) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return false;

    _setLoading(true);
    _errorMessage = null;
    try {
      await _firestoreService.updateTask(
        uid: uid,
        taskId: taskId,
        date: date,
        subject: subject,
        topic: topic,
      );
      await refresh();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteTask({required String taskId}) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return false;

    _setLoading(true);
    _errorMessage = null;
    try {
      await _firestoreService.deleteTask(uid: uid, taskId: taskId);
      await refresh();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateTaskDone({
    required String taskId,
    required bool isDone,
  }) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return false;

    try {
      await _firestoreService.updateTaskDone(
        uid: uid,
        taskId: taskId,
        isDone: isDone,
      );
      await refresh();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> createStudyPlan({
    required String subjectName,
    required String examDate,
    required String studyHolidays,
  }) async {
    final uid = _uid;
    if (uid == null || uid.isEmpty) return false;

    _setLoading(true);
    _errorMessage = null;
    try {
      await _firestoreService.addStudyPlan(
        uid: uid,
        subjectName: subjectName,
        examDate: examDate,
        studyHolidays: studyHolidays,
      );
      await refresh();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
