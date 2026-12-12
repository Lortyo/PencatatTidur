import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pencatat_tidur/controllers/sleep_controller.dart';
import 'package:pencatat_tidur/pages/history_page.dart';
import 'package:pencatat_tidur/services/sleep_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('menampilkan format yang benar lalu menghapus', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = SleepController(SleepStorage());
    await controller.load();
    await controller.save(
      date: DateTime(2026, 12, 11),
      bedtime: DateTime(2026, 12, 10, 22, 30),
      waketime: DateTime(2026, 12, 11, 6),
      quality: 4,
    );
    await tester.pumpWidget(
      MaterialApp(home: HistoryPage(controller: controller)),
    );

    expect(find.text('Jum, 11 Des 2026'), findsOneWidget);
    expect(find.text('7j 30m  •  22:30 - 06:00'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada catatan tidur'), findsOneWidget);
  });
}
