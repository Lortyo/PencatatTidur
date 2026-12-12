import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pencatat_tidur/widgets/sleep_chart.dart';

void main() {
  testWidgets('grafik punya 7 batang', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SleepChart(records: [], targetHours: 8)),
      ),
    );
    final chart = tester.widget<BarChart>(find.byType(BarChart));
    expect(chart.data.barGroups.length, 7);
  });
}
