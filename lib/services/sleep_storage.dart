import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/sleep_record.dart';

class SleepStorage {
  static const _recordsKey = 'sleep_records';
  static const _targetKey = 'target_hours';
  static const _reminderEnabledKey = 'reminder_enabled';
  static const _reminderTimeKey = 'reminder_time';

  Future<List<SleepRecord>> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_recordsKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => SleepRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveRecords(List<SleepRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _recordsKey,
      jsonEncode(records.map((r) => r.toJson()).toList()),
    );
  }

  Future<({double targetHours, bool reminderEnabled, String reminderTime})>
  loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      targetHours: prefs.getDouble(_targetKey) ?? 8.0,
      reminderEnabled: prefs.getBool(_reminderEnabledKey) ?? false,
      reminderTime: prefs.getString(_reminderTimeKey) ?? '22:00',
    );
  }

  Future<void> saveSettings({
    required double targetHours,
    required bool reminderEnabled,
    required String reminderTime,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_targetKey, targetHours);
    await prefs.setBool(_reminderEnabledKey, reminderEnabled);
    await prefs.setString(_reminderTimeKey, reminderTime);
  }
}
