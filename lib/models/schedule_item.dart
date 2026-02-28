class ScheduleItem {
  final int? id;
  final String groupCode;
  final String period;
  final String day;
  final int? lessonNumber;
  final String time;
  final String subject;
  final String? subjectUrl;
  final String? teacher;
  final String? teacherUrl;
  final String? room;
  final String? roomUrl;
  final String subgroup;
  final DateTime parsedAt;

  ScheduleItem({
    this.id,
    required this.groupCode,
    this.period = '',
    required this.day,
    this.lessonNumber,
    required this.time,
    required this.subject,
    this.subjectUrl,
    this.teacher,
    this.teacherUrl,
    this.room,
    this.roomUrl,
    this.subgroup = '',
    required this.parsedAt,
  });

  factory ScheduleItem.fromJson(Map<String, dynamic> json) {
    return ScheduleItem(
      id: json['id'] as int?,
      groupCode: json['group_code'] ?? '',
      period: json['period'] ?? '',
      day: json['day'] ?? '',
      lessonNumber: json['lesson_number'] as int?,
      time: json['time'] ?? '',
      subject: json['subject'] ?? '',
      subjectUrl: json['subject_url'],
      teacher: json['teacher'],
      teacherUrl: json['teacher_url'],
      room: json['room'],
      roomUrl: json['room_url'],
      subgroup: json['subgroup'] ?? '',
      parsedAt: DateTime.parse(json['parsed_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'group_code': groupCode,
      'period': period,
      'day': day,
      'lesson_number': lessonNumber,
      'time': time,
      'subject': subject,
      'subject_url': subjectUrl,
      'teacher': teacher,
      'teacher_url': teacherUrl,
      'room': room,
      'room_url': roomUrl,
      'subgroup': subgroup,
      'parsed_at': parsedAt.toIso8601String(),
    };
  }

  // Получить день недели из даты
  String get dayName {
    // Извлекаем название дня из поля day (например, "Понедельник, 9 сентября")
    final parts = day.split(',');
    return parts.isNotEmpty ? parts[0].trim() : '';
  }

  // Получить номер пары с суффиксом
  String get lessonDisplay {
    if (lessonNumber == null) return '';
    return '${lessonNumber} пара';
  }
}