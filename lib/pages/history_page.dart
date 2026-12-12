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
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Tidur')),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final records = controller.records;
          if (records.isEmpty) {
            return const Center(child: Text('Belum ada catatan tidur'));
          }
          return ListView.separated(
            itemCount: records.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final record = records[index];
              return ListTile(
                onTap: () => _edit(context, record),
                title: Text(formatDate(record.date)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${formatDuration(record.durationMinutes)}  •  '
                      '${time.format(record.bedtime)} - '
                      '${time.format(record.waketime)}',
                    ),
                    Row(
                      children: [
                        for (var i = 1; i <= 5; i++)
                          Icon(
                            i <= record.quality
                                ? Icons.star
                                : Icons.star_border,
                            size: 18,
                            color: Theme.of(context).colorScheme.secondary,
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
              );
            },
          );
        },
      ),
    );
  }
}
