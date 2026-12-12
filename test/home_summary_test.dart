import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pencatat_tidur/controllers/sleep_controller.dart';
import 'package:pencatat_tidur/main.dart';
import 'package:pencatat_tidur/services/sleep_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting('id_ID'));

  testWidgets('ringkasan dihitung dengan benar', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = SleepController(SleepStorage());
    await controller.load();
    final now = DateTime.now();
    DateTime at(int daysAgo, int hour) =>
        DateTime(now.year, now.month, now.day - daysAgo, hour);

    // Hari ini: 01:00 - 08:00. Kemarin: 22:00 - 06:00.
    await controller.save(
      date: at(0, 0),
      bedtime: at(0, 1),
      waketime: at(0, 8),
      quality: 4,
    );
    await controller.save(
      date: at(1, 0),
      bedtime: at(2, 22),
      waketime: at(1, 6),
      quality: 3,
    );

    await tester.pumpWidget(SleepApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('15j 0m'), findsOneWidget);
    expect(find.text('7j 30m'), findsOneWidget);
    expect(find.text('3.5 / 5'), findsOneWidget);
    expect(find.text('41j 0m'), findsOneWidget);
    expect(find.textContaining('selisih 3j 0m'), findsOneWidget);
  });
}
