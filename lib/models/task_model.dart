class TaskModel {
  const TaskModel({
    required this.id,
    required this.date,
    required this.subject,
    required this.topic,
    required this.isDone,
    required this.createdAt,
  });

  final String id;
  final String date;
  final String subject;
  final String topic;
  final bool isDone;
  final DateTime? createdAt;

  factory TaskModel.fromMap(Map<String, dynamic> data, String id) {
    return TaskModel(
      id: id,
      date: (data['date'] as String?) ?? '',
      subject: (data['subject'] as String?) ?? '',
      topic: (data['topic'] as String?) ?? '',
      isDone: (data['isDone'] as bool?) ?? false,
      createdAt: data['createdAt'] != null
          ? DateTime.tryParse(data['createdAt'].toString())
          : null,
    );
  }
}
