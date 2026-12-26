class NoteItem {
  const NoteItem({
    required this.id,
    required this.title,
    required this.content,
    required this.course,
    this.isImportant = false,
    required this.updatedAt,
    this.isSynced = false,
  });

  final String id;
  final String title;
  final String content;
  final String course;
  final bool isImportant;
  final DateTime updatedAt;
  final bool isSynced;

  NoteItem copyWith({
    String? id,
    String? title,
    String? content,
    String? course,
    bool? isImportant,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return NoteItem(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      course: course ?? this.course,
      isImportant: isImportant ?? this.isImportant,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'course': course,
      'is_important': isImportant ? 1 : 0,
      'updated_at': updatedAt.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
    };
  }

  factory NoteItem.fromMap(Map<String, dynamic> map) {
    return NoteItem(
      id: map['id'] as String,
      title: map['title'] as String? ?? '',
      content: map['content'] as String? ?? '',
      course: map['course'] as String? ?? 'Umum',
      isImportant: (map['is_important'] as int? ?? 0) == 1,
      updatedAt:
          DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
      isSynced: (map['is_synced'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'content': content,
      'course': course,
      'isImportant': isImportant,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory NoteItem.fromFirestore(String id, Map<String, dynamic> data) {
    return NoteItem(
      id: id,
      title: data['title'] as String? ?? '',
      content: data['content'] as String? ?? '',
      course: data['course'] as String? ?? 'Umum',
      isImportant: data['isImportant'] as bool? ?? false,
      updatedAt:
          DateTime.tryParse(data['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      isSynced: true,
    );
  }
}
