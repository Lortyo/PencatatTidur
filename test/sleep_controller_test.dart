import 'package:flutter_test/flutter_test.dart';
import 'package:pencatat_tidur/controllers/sleep_controller.dart';
import 'package:pencatat_tidur/services/sleep_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<SleepController> open() async {
    final controller = SleepController(SleepStorage());
    await controller.load();
    return controller;
  }

  Future<void> add(SleepController c, int quality) => c.save(
    date: DateTime(2026, 12, 11),
    bedtime: DateTime(2026, 12, 10, 23),
    waketime: DateTime(2026, 12, 11, 7),
    quality: quality,
  );

  test('tanggal yang sama menimpa data lama dan tersimpan', () async {
    final controller = await open();
    await add(controller, 3);
    await add(controller, 5);

    final reloaded = await open();
    expect(reloaded.records.length, 1);
    expect(reloaded.records.first.quality, 5);

    await reloaded.delete(reloaded.records.first.id);
    expect((await open()).records, isEmpty);
  });

  test('target default 8, dibatasi 4-12, dan tersimpan', () async {
    final controller = await open();
    expect(controller.targetHours, 8);
    await controller.updateSettings(targetHours: 20);
    expect((await open()).targetHours, 12);
  });
}
