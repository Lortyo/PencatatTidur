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
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Durasi Tidur',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 24),
            SleepChart(records: records, targetHours: targetHours),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: onDetail,
                    icon: const Icon(Icons.bar_chart),
                    label: const Text('Grafik Detail'),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: onHistory,
                    icon: const Icon(Icons.history),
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