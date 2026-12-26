class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.course,
    this.description = '',
    required this.deadline,
    this.isCompleted = false,
    this.isSynced = false,
  });

  final String id;
  final String title;
  final String course;
  final String description;
  final DateTime deadline;
  final bool isCompleted;
  final bool isSynced;

  bool isOverdue([DateTime? reference]) {
    final now = reference ?? DateTime.now();
    return !isCompleted && deadline.isBefore(now);
  }

  bool isApproachingDeadline([DateTime? reference, int withinDays = 3]) {
    if (isCompleted) return false;
    final now = reference ?? DateTime.now();
    final diff = deadline.difference(now);
    return !diff.isNegative && diff.inHours <= withinDays * 24;
  }

  int daysRemaining([DateTime? reference]) {
    final now = reference ?? DateTime.now();
    final startToday = DateTime(now.year, now.month, now.day);
    final target = DateTime(deadline.year, deadline.month, deadline.day);
    return target.difference(startToday).inDays;
  }

  TaskItem copyWith({
    String? id,
    String? title,
    String? course,
    String? description,
    DateTime? deadline,
    bool? isCompleted,
    bool? isSynced,
  }) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      course: course ?? this.course,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      isCompleted: isCompleted ?? this.isCompleted,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'course': course,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'is_completed': isCompleted ? 1 : 0,
      'is_synced': isSynced ? 1 : 0,
    };
  }

  factory TaskItem.fromMap(Map<String, dynamic> map) {
    return TaskItem(
      id: map['id'] as String,
      title: map['title'] as String? ?? '',
      course: map['course'] as String? ?? 'Umum',
      description: map['description'] as String? ?? '',
      deadline:
          DateTime.tryParse(map['deadline'] as String? ?? '') ?? DateTime.now(),
      isCompleted: (map['is_completed'] as int? ?? 0) == 1,
      isSynced: (map['is_synced'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'course': course,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory TaskItem.fromFirestore(String id, Map<String, dynamic> data) {
    return TaskItem(
      id: id,
      title: data['title'] as String? ?? '',
      course: data['course'] as String? ?? 'Umum',
      description: data['description'] as String? ?? '',
      deadline:
          DateTime.tryParse(data['deadline'] as String? ?? '') ??
          DateTime.now(),
      isCompleted: data['isCompleted'] as bool? ?? false,
      isSynced: true,
    );
  }
}
