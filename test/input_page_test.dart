import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pencatat_tidur/controllers/sleep_controller.dart';
import 'package:pencatat_tidur/main.dart';
import 'package:pencatat_tidur/services/sleep_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<SleepController> openForm(
    WidgetTester tester, {
    bool withRecord = false,
  }) async {
    final controller = SleepController(SleepStorage());
    await controller.load();
    if (withRecord) {
      final today = DateUtils.dateOnly(DateTime.now());
      await controller.save(
        date: today,
        bedtime: DateTime(today.year, today.month, today.day - 1, 23),
        waketime: DateTime(today.year, today.month, today.day, 7),
        quality: 3,
      );
    }
    await tester.pumpWidget(SleepApp(controller: controller));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    return controller;
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('form kosong tidak bisa disimpan', (tester) async {
    await openForm(tester);
    await tapVisible(tester, find.byKey(const Key('saveButton')));
    expect(find.text('Pilih jam tidur dan jam bangun'), findsOneWidget);
  });

  testWidgets('data lama tampil, rating diubah, lalu ditimpa', (tester) async {
    final controller = await openForm(tester, withRecord: true);
    expect(find.text('Durasi: 8j 0m'), findsOneWidget);

    await tapVisible(tester, find.byKey(const Key('star5')));
    await tapVisible(tester, find.byKey(const Key('saveButton')));
    await tapVisible(tester, find.text('Timpa'));

    expect(find.text('Catatan disimpan'), findsOneWidget);
    expect(controller.records.single.quality, 5);
  });
}
