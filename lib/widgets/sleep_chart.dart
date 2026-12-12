import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/sleep_record.dart';

const _days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

class SleepChart extends StatelessWidget {
  const SleepChart({
    super.key,
    required this.records,
    required this.targetHours,
    this.height = 220,
    this.endDate,
  });

  /// Hari terakhir di grafik. Kosong berarti hari ini.
  final DateTime? endDate;

  final List<SleepRecord> records;
  final double targetHours;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final now = endDate ?? DateTime.now();
    final dates = List.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day - 6 + i),
    );
    // Hari tanpa catatan bernilai 0.
    final hours = dates.map((date) {
      for (final r in records) {
        if (DateUtils.isSameDay(r.date, date)) return r.durationMinutes / 60;
      }
      return 0.0;
    }).toList();
    final maxY = max(targetHours, hours.reduce(max)).ceilToDouble() + 2;

    return SizedBox(
      height: height,
      child: BarChart(
        BarChartData(
          maxY: maxY,
          alignment: BarChartAlignment.spaceAround,
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: 2,
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 32,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text(_days[dates[value.toInt()].weekday - 1]),
                ),
              ),
            ),
          ),
          extraLinesData: ExtraLinesData(
            extraLinesOnTop: false,
            horizontalLines: [
              HorizontalLine(
                y: targetHours,
                color: scheme.error,
                strokeWidth: 2,
                dashArray: [6, 4],
              ),
            ],
          ),
          // Angka durasi selalu tampil di atas batang.
          barTouchData: BarTouchData(
            enabled: false,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => scheme.surfaceContainerLow,
              tooltipPadding: const EdgeInsets.symmetric(horizontal: 2),
              tooltipMargin: 2,
              getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                  BarTooltipItem(
                    '${rod.toY.toStringAsFixed(1)}j',
                    TextStyle(fontSize: 11, color: scheme.onSurface),
                  ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < 7; i++)
              BarChartGroupData(
                x: i,
                showingTooltipIndicators: hours[i] > 0 ? [0] : [],
                barRods: [
                  BarChartRodData(
                    toY: hours[i],
                    width: 20,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4),
                    ),
                    color: hours[i] < targetHours
                        ? scheme.secondary
                        : scheme.primary,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
