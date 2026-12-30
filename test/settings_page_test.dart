import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pencatat_tidur/controllers/sleep_controller.dart';
import 'package:pencatat_tidur/main.dart';
import 'package:pencatat_tidur/services/sleep_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('target dan pengingat tersimpan', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = SleepController(SleepStorage());
    await controller.load();
    await tester.pumpWidget(SleepApp(controller: controller));

    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    tester.widget<Slider>(find.byType(Slider)).onChanged!(7);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(find.text('Target kamu: 7 jam per malam'), findsOneWidget);
    expect(find.text('Alarm berbunyi setiap hari pada 22:00'), findsOneWidget);

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(controller.targetHours, 7);
    expect(controller.reminderEnabled, isTrue);
    expect(find.text('Pengaturan disimpan'), findsOneWidget);
  });
}
