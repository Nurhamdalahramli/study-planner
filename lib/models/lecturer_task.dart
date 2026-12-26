class LecturerTask {
  const LecturerTask({
    this.id,
    required this.userId,
    required this.title,
    required this.completed,
  });

  final int? id;
  final int userId;
  final String title;
  final bool completed;

  factory LecturerTask.fromJson(Map<String, dynamic> json) {
    return LecturerTask(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse('${json['id']}'),
      userId: json['userId'] is int
          ? json['userId'] as int
          : int.tryParse('${json['userId']}') ?? 1,
      title: json['title'] as String? ?? '',
      completed: json['completed'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'title': title,
      'completed': completed,
    };
  }
}
