import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pencatat_tidur/controllers/sleep_controller.dart';
import 'package:pencatat_tidur/pages/chart_page.dart';
import 'package:pencatat_tidur/services/sleep_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('statistik mengikuti minggu yang dipilih', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = SleepController(SleepStorage());
    await controller.load();
    final now = DateTime.now();

    Future<void> add(int daysAgo, int hours) {
      final date = DateTime(now.year, now.month, now.day - daysAgo);
      final wake = DateTime(date.year, date.month, date.day, 7);
      return controller.save(
        date: date,
        bedtime: wake.subtract(Duration(hours: hours)),
        waketime: wake,
        quality: 4,
      );
    }

    await add(0, 8);
    await add(8, 5);
    await tester
        .pumpWidget(MaterialApp(home: ChartPage(controller: controller)));

    // Total dan rata-rata sama karena hanya 1 catatan per minggu.
    expect(find.text('8j 0m'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Minggu sebelumnya'));
    await tester.pumpAndSettle();
    expect(find.text('5j 0m'), findsNWidgets(2));
  });
}