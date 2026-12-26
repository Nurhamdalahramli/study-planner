class ScheduleItem {
  const ScheduleItem({
    required this.id,
    required this.course,
    required this.day,
    required this.timeSlot,
    required this.room,
    this.lecturer = '',
    this.isSynced = false,
  });

  final String id;
  final String course;
  final String day;
  final String timeSlot;
  final String room;
  final String lecturer;
  final bool isSynced;

  static const List<String> validDays = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
  ];

  ScheduleItem copyWith({
    String? id,
    String? course,
    String? day,
    String? timeSlot,
    String? room,
    String? lecturer,
    bool? isSynced,
  }) {
    return ScheduleItem(
      id: id ?? this.id,
      course: course ?? this.course,
      day: day ?? this.day,
      timeSlot: timeSlot ?? this.timeSlot,
      room: room ?? this.room,
      lecturer: lecturer ?? this.lecturer,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'course': course,
      'day': day,
      'time_slot': timeSlot,
      'room': room,
      'lecturer': lecturer,
      'is_synced': isSynced ? 1 : 0,
    };
  }

  factory ScheduleItem.fromMap(Map<String, dynamic> map) {
    return ScheduleItem(
      id: map['id'] as String,
      course: map['course'] as String? ?? '',
      day: map['day'] as String? ?? 'Senin',
      timeSlot: map['time_slot'] as String? ?? '',
      room: map['room'] as String? ?? '',
      lecturer: map['lecturer'] as String? ?? '',
      isSynced: (map['is_synced'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'course': course,
      'day': day,
      'timeSlot': timeSlot,
      'room': room,
      'lecturer': lecturer,
    };
  }

  factory ScheduleItem.fromFirestore(String id, Map<String, dynamic> data) {
    return ScheduleItem(
      id: id,
      course: data['course'] as String? ?? '',
      day: data['day'] as String? ?? 'Senin',
      timeSlot: data['timeSlot'] as String? ?? '',
      room: data['room'] as String? ?? '',
      lecturer: data['lecturer'] as String? ?? '',
      isSynced: true,
    );
  }
}
