import 'dart:math';

import 'package:flutter/material.dart';

import '../models/sleep_record.dart';

/// Menyusun jam tidur dan bangun dari tanggal bangun.
/// Kalau jam tidur tidak lebih awal dari jam bangun, berarti tidurnya kemarin.
({DateTime bedtime, DateTime waketime}) buildSleepTimes(
  DateTime date,
  TimeOfDay bed,
  TimeOfDay wake,
) {
  final waketime = DateTime(
    date.year,
    date.month,
    date.day,
    wake.hour,
    wake.minute,
  );
  var bedtime = DateTime(date.year, date.month, date.day, bed.hour, bed.minute);
  if (!bedtime.isBefore(waketime)) {
    bedtime = DateTime(
      date.year,
      date.month,
      date.day - 1,
      bed.hour,
      bed.minute,
    );
  }
  return (bedtime: bedtime, waketime: waketime);
}

/// Catatan dalam 7 hari terakhir, termasuk hari ini.
List<SleepRecord> last7Days(List<SleepRecord> records, DateTime today) {
  final start = DateTime(today.year, today.month, today.day - 6);
  final end = DateTime(today.year, today.month, today.day + 1);
  return records
      .where((r) => !r.date.isBefore(start) && r.date.isBefore(end))
      .toList();
}

int totalMinutes(List<SleepRecord> records) =>
    records.fold(0, (sum, r) => sum + r.durationMinutes);

/// Rata-rata dihitung dari malam yang ada catatannya saja.
int averageMinutes(List<SleepRecord> records) =>
    records.isEmpty ? 0 : (totalMinutes(records) / records.length).round();

double averageQuality(List<SleepRecord> records) => records.isEmpty
    ? 0
    : records.fold(0, (sum, r) => sum + r.quality) / records.length;

double sleepDebtHours(List<SleepRecord> records, double targetHours) =>
    max(0.0, targetHours * 7 - totalMinutes(records) / 60);

/// Menit dihitung dengan jam 00:00-11:59 dianggap lewat tengah malam.
int bedtimeToMinutes(DateTime bedtime) {
  final minutes = bedtime.hour * 60 + bedtime.minute;
  return minutes < 720 ? minutes + 1440 : minutes;
}

/// Selisih antara jam tidur paling awal dan paling akhir, dalam menit.
int bedtimeSpreadMinutes(List<SleepRecord> records) {
  if (records.length < 2) return 0;
  final values = records.map((r) => bedtimeToMinutes(r.bedtime)).toList();
  return values.reduce(max) - values.reduce(min);
}

bool isScheduleInconsistent(List<SleepRecord> records) =>
    bedtimeSpreadMinutes(records) > 120;

/// Contoh: 450 menjadi "7j 30m".
String formatDuration(int minutes) => '${minutes ~/ 60}j ${minutes % 60}m';
