import 'package:intl/intl.dart';

/// Satu catatan tidur. [date] adalah tanggal bangun, unik per catatan.
class SleepRecord {
  const SleepRecord({
    required this.id,
    required this.date,
    required this.bedtime,
    required this.waketime,
    required this.quality,
  });

  final String id;
  final DateTime date;
  final DateTime bedtime;
  final DateTime waketime;
  final int quality; // 1-5

  int get durationMinutes => waketime.difference(bedtime).inMinutes;

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': DateFormat('yyyy-MM-dd').format(date),
    'bedtime': bedtime.toIso8601String(),
    'waketime': waketime.toIso8601String(),
    'duration_minutes': durationMinutes,
    'quality': quality,
  };

  factory SleepRecord.fromJson(Map<String, dynamic> json) => SleepRecord(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    bedtime: DateTime.parse(json['bedtime'] as String),
    waketime: DateTime.parse(json['waketime'] as String),
    quality: json['quality'] as int,
  );
}
