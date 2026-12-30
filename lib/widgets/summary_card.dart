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

  Widget _metricTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String label,
    required Widget value,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          DefaultTextStyle(
            style: theme.textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
            child: value,
          ),
        ],
      ),
    );
  }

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
            Row(
              children: [
                Icon(Icons.summarize_outlined, size: 20, color: scheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Ringkasan 7 Hari',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _metricTile(
                    context,
                    icon: Icons.bedtime_rounded,
                    iconColor: scheme.primary,
                    label: 'Total tidur',
                    value: Text(formatDuration(totalMinutes(records))),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _metricTile(
                    context,
                    icon: Icons.schedule_rounded,
                    iconColor: scheme.primary,
                    label: 'Rata-rata / malam',
                    value: Text(formatDuration(averageMinutes(records))),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _metricTile(
                    context,
                    icon: Icons.star_rounded,
                    iconColor: scheme.secondary,
                    label: 'Rata-rata kualitas',
                    value: Text('${averageQuality(records).toStringAsFixed(1)} / 5'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _metricTile(
                    context,
                    icon: Icons.battery_alert_rounded,
                    iconColor: debtMinutes > 0 ? scheme.error : scheme.primary,
                    label: 'Utang tidur',
                    value: debtMinutes > 0
                        ? Badge(
                            backgroundColor: scheme.error,
                            textColor: scheme.onError,
                            label: Text(formatDuration(debtMinutes)),
                          )
                        : Text(formatDuration(0)),
                  ),
                ),
              ],
            ),
            if (isScheduleInconsistent(records)) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: scheme.onErrorContainer,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Jadwal tidur kamu tidak konsisten '
                        '(selisih ${formatDuration(bedtimeSpreadMinutes(records))})',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onErrorContainer,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
