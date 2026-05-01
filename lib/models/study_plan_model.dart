class StudyPlanModel {
  const StudyPlanModel({
    required this.id,
    required this.subjectName,
    required this.examDate,
    required this.studyHolidays,
    required this.generatedAt,
  });

  final String id;
  final String subjectName;
  final String examDate;
  final String studyHolidays;
  final DateTime? generatedAt;

  factory StudyPlanModel.fromMap(Map<String, dynamic> data, String id) {
    return StudyPlanModel(
      id: id,
      subjectName: (data['subjectName'] as String?) ?? '',
      examDate: (data['examDate'] as String?) ?? '',
      studyHolidays: (data['studyHolidays'] as String?) ?? '',
      generatedAt: data['generatedAt'] != null
          ? DateTime.tryParse(data['generatedAt'].toString())
          : null,
    );
  }
}
