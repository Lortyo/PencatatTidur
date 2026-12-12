import 'package:flutter_test/flutter_test.dart';
import 'package:pencatat_tidur/controllers/sleep_controller.dart';
import 'package:pencatat_tidur/main.dart';
import 'package:pencatat_tidur/services/sleep_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Home menampilkan judul', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = SleepController(SleepStorage());
    await controller.load();
    await tester.pumpWidget(SleepApp(controller: controller));
    await tester.pumpAndSettle();
    expect(find.text('Pencatat Tidur'), findsOneWidget);
  });
}
