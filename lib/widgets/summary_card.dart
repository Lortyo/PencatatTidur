import 'package:flutter/material.dart';

import '../models/sleep_record.dart';
import '../utils/sleep_calculator.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.records,
    required this.targetHours,
  });

  /// Catatan 7 hari terakhir.
  final List<SleepRecord> records;
  final double targetHours;

  Widget _row(String label, Widget value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [Text(label), value],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final debtMinutes = (sleepDebtHours(records, targetHours) * 60).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Ringkasan 7 Hari', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            _row('Total tidur', Text(formatDuration(totalMinutes(records)))),
            _row(
              'Rata-rata per malam',
              Text(formatDuration(averageMinutes(records))),
            ),
            _row(
              'Rata-rata kualitas',
              Text('${averageQuality(records).toStringAsFixed(1)} / 5'),
            ),
            _row(
              'Utang tidur',
              debtMinutes > 0
                  ? Badge(
                      backgroundColor: scheme.error,
                      textColor: scheme.onError,
                      label: Text(formatDuration(debtMinutes)),
                    )
                  : Text(formatDuration(0)),
            ),
            if (isScheduleInconsistent(records)) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '⚠️ Jadwal tidur kamu tidak konsisten '
                  '(selisih ${formatDuration(bedtimeSpreadMinutes(records))})',
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
