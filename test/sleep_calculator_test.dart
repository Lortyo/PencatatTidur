import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencatat_tidur/models/sleep_record.dart';
import 'package:pencatat_tidur/utils/sleep_calculator.dart';

SleepRecord record(
  int bedHour,
  int bedMin,
  int wakeHour,
  int wakeMin, {
  int day = 11,
}) {
  final date = DateTime(2026, 12, day);
  final times = buildSleepTimes(
    date,
    TimeOfDay(hour: bedHour, minute: bedMin),
    TimeOfDay(hour: wakeHour, minute: wakeMin),
  );
  return SleepRecord(
    id: '$day',
    date: date,
    bedtime: times.bedtime,
    waketime: times.waketime,
    quality: 4,
  );
}

void main() {
  test('durasi, termasuk yang melewati tengah malam', () {
    expect(record(23, 0, 7, 0).durationMinutes, 480);
    expect(record(23, 30, 6, 45).durationMinutes, 435);
    expect(record(1, 0, 9, 0).durationMinutes, 480);
  });

  test('utang tidur', () {
    // 5 malam x 10 jam = 50 jam
    final fifty = List.generate(5, (i) => record(21, 0, 7, 0, day: i + 1));
    expect(sleepDebtHours(fifty, 8), 6);
    // 6 malam x 10 jam = 60 jam
    final sixty = List.generate(6, (i) => record(21, 0, 7, 0, day: i + 1));
    expect(sleepDebtHours(sixty, 8), 0);
    // 7 malam x 7 jam = 49 jam
    final exact = List.generate(7, (i) => record(23, 0, 6, 0, day: i + 1));
    expect(sleepDebtHours(exact, 7), 0);
  });

  test('peringatan jadwal', () {
    bool check(int h, int m) => isScheduleInconsistent([
      record(22, 0, 6, 0),
      record(h, m, 8, 0, day: 10),
    ]);
    expect(check(23, 30), isFalse);
    expect(check(1, 0), isTrue);
    expect(
      isScheduleInconsistent([
        record(23, 0, 6, 0),
        record(2, 30, 9, 0, day: 10),
      ]),
      isTrue,
    );
  });

  test('hanya 7 hari terakhir yang dihitung', () {
    final records = [
      for (var day = 1; day <= 12; day++) record(22, 0, 6, 0, day: day),
    ];
    final result = last7Days(records, DateTime(2026, 12, 12, 18));
    expect(result.length, 7);
    expect(result.first.date, DateTime(2026, 12, 6));
  });

  test('JSON bolak-balik dan format durasi', () {
    final copy = SleepRecord.fromJson(record(23, 30, 6, 45).toJson());
    expect(copy.date, DateTime(2026, 12, 11));
    expect(copy.durationMinutes, 435);
    expect(formatDuration(450), '7j 30m');
  });
}
