import 'package:flutter/material.dart';

import '../models/sleep_record.dart';
import 'sleep_chart.dart';

class ChartCard extends StatelessWidget {
  const ChartCard({
    super.key,
    required this.records,
    required this.targetHours,
    required this.onDetail,
    required this.onHistory,
  });

  final List<SleepRecord> records;
  final double targetHours;
  final VoidCallback onDetail;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.insights_rounded, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Durasi Tidur',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Target ${targetHours.round()}j',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SleepChart(records: records, targetHours: targetHours),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: onDetail,
                    icon: const Icon(Icons.bar_chart_rounded),
                    label: const Text('Grafik Detail'),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: onHistory,
                    icon: const Icon(Icons.history_rounded),
                    label: const Text('Lihat Semua'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
