import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../controllers/sleep_controller.dart';
import '../models/sleep_record.dart';
import '../utils/date_text.dart';
import '../utils/sleep_calculator.dart';
import 'input_page.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.controller});

  final SleepController controller;

  Future<void> _edit(BuildContext context, SleepRecord record) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => InputPage(controller: controller, record: record),
      ),
    );
    if (saved == true) {
      messenger.showSnackBar(const SnackBar(content: Text('Catatan disimpan')));
    }
  }

  Future<void> _delete(BuildContext context, SleepRecord record) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus catatan?'),
        content: Text('Catatan ${formatDate(record.date)} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) await controller.delete(record.id);
  }

  @override
  Widget build(BuildContext context) {
    final time = DateFormat('HH:mm');
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Tidur')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final records = controller.records;
          if (records.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.history_toggle_off_rounded,
                      size: 48,
                      color: scheme.primary,
                    ),
                    const SizedBox(height: 12),
                    const Text('Belum ada catatan tidur'),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: records.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final record = records[index];
              return Card(
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  onTap: () => _edit(context, record),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.bedtime_rounded, color: scheme.primary),
                  ),
                  title: Text(
                    formatDate(record.date),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        '${formatDuration(record.durationMinutes)}  •  '
                        '${time.format(record.bedtime)} - '
                        '${time.format(record.waketime)}',
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          for (var i = 1; i <= 5; i++)
                            Icon(
                              i <= record.quality
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              size: 18,
                              color: scheme.secondary,
                            ),
                        ],
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(context, record),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
