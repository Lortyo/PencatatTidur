import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/sleep_record.dart';
import '../services/notification_service.dart';
import '../services/sleep_storage.dart';

class SleepController extends ChangeNotifier {
  SleepController(this._storage, {this._notifications});

  final SleepStorage _storage;
  final NotificationService? _notifications;
  final List<SleepRecord> _records = [];

  bool _loading = true;
  double _targetHours = 8;
  bool _reminderEnabled = false;
  String _reminderTime = '22:00';

  bool get loading => _loading;
  List<SleepRecord> get records => List.unmodifiable(_records);
  double get targetHours => _targetHours;
  bool get reminderEnabled => _reminderEnabled;
  String get reminderTime => _reminderTime;

  Future<void> load() async {
    _records
      ..clear()
      ..addAll(await _storage.loadRecords());
    _sort();
    final settings = await _storage.loadSettings();
    _targetHours = settings.targetHours;
    _reminderEnabled = settings.reminderEnabled;
    _reminderTime = settings.reminderTime;
    _loading = false;
    notifyListeners();
  }

  SleepRecord? recordOn(DateTime date) {
    for (final record in _records) {
      if (DateUtilsLite.sameDay(record.date, date)) return record;
    }
    return null;
  }

  /// Catatan lama di tanggal yang sama akan ditimpa.
  Future<void> save({
    required DateTime date,
    required DateTime bedtime,
    required DateTime waketime,
    required int quality,
  }) async {
    _records.removeWhere((r) => DateUtilsLite.sameDay(r.date, date));
    _records.add(SleepRecord(
      id: const Uuid().v4(),
      date: DateTime(date.year, date.month, date.day),
      bedtime: bedtime,
      waketime: waketime,
      quality: quality,
    ));
    _sort();
    notifyListeners();
    await _storage.saveRecords(_records);
  }

  Future<void> delete(String id) async {
    _records.removeWhere((r) => r.id == id);
    notifyListeners();
    await _storage.saveRecords(_records);
  }

  /// Mengembalikan false kalau izin notifikasi ditolak.
  Future<bool> updateSettings({
    double? targetHours,
    bool? reminderEnabled,
    String? reminderTime,
  }) async {
    _targetHours = (targetHours ?? _targetHours).clamp(4, 12).toDouble();
    _reminderEnabled = reminderEnabled ?? _reminderEnabled;
    _reminderTime = reminderTime ?? _reminderTime;

    var ok = true;
    final notifications = _notifications;
    if (notifications != null) {
      if (_reminderEnabled) {
        ok = await notifications.schedule(_reminderTime);
        if (!ok) _reminderEnabled = false;
      } else {
        await notifications.cancel();
      }
    }

    notifyListeners();
    await _storage.saveSettings(
      targetHours: _targetHours,
      reminderEnabled: _reminderEnabled,
      reminderTime: _reminderTime,
    );
    return ok;
  }

  void _sort() => _records.sort((a, b) => b.date.compareTo(a.date));
}

class DateUtilsLite {
  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}