// lib/models/time_slot.dart

class TimeSlot {
  final String? date;
  final String? startTime;
  final String? endTime;
  final String? duration;
  final String? recurrence;

  const TimeSlot({
    this.date,
    this.startTime,
    this.endTime,
    this.duration,
    this.recurrence,
  });

  factory TimeSlot.fromJson(Map<String, dynamic> json) => TimeSlot(
        date: json['date'],
        startTime: json['startTime'],
        endTime: json['endTime'],
        duration: json['duration'],
        recurrence: json['recurrence'],
      );

  Map<String, dynamic> toJson() => {
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'duration': duration,
        'recurrence': recurrence,
      };

  String get formattedTime {
    final parts = <String>[];
    if (startTime != null) parts.add(startTime!);
    if (endTime != null) parts.add('- $endTime');
    if (duration != null) parts.add('• $duration');
    return parts.join(' ');
  }

  String get formattedDateAndTime {
    final parts = <String>[];
    if (date != null) parts.add(date!);
    if (startTime != null) parts.add(startTime!);
    if (duration != null) parts.add('• $duration');
    return parts.join(' ');
  }

  TimeSlot copyWith({
    String? date,
    String? startTime,
    String? endTime,
    String? duration,
    String? recurrence,
  }) {
    return TimeSlot(
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      recurrence: recurrence ?? this.recurrence,
    );
  }
}
