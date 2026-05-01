class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.name,
    required this.examDate,
    required this.studyHolidays,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String examDate;
  final String studyHolidays;
  final DateTime? createdAt;

  factory SubjectModel.fromMap(Map<String, dynamic> data, String id) {
    return SubjectModel(
      id: id,
      name: (data['name'] as String?) ?? '',
      examDate: (data['examDate'] as String?) ?? '',
      studyHolidays: (data['studyHolidays'] as String?) ?? '',
      createdAt: data['createdAt'] != null
          ? DateTime.tryParse(data['createdAt'].toString())
          : null,
    );
  }
}
