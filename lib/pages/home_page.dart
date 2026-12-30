import 'package:flutter/material.dart';

import '../controllers/sleep_controller.dart';
import '../utils/sleep_calculator.dart';
import '../widgets/chart_card.dart';
import '../widgets/summary_card.dart';
import 'chart_page.dart';
import 'history_page.dart';
import 'input_page.dart';
import 'settings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller});

  final SleepController controller;

  /// Membuka halaman, lalu menampilkan [message] kalau hasilnya disimpan.
  Future<void> _openAndNotify(
      BuildContext context, Widget page, String message) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => page));
    if (saved == true) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  void _open(BuildContext context, Widget page) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Widget _buildHeroCard(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final gradientColors = dark
        ? const [Color(0xFF1E2756), Color(0xFF283593)]
        : const [Color(0xFF3949AB), Color(0xFF1A237E)];
    const fg = Colors.white;
    final alarmActive = controller.reminderEnabled;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: fg.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.nights_stay_rounded,
              color: fg,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Target ${controller.targetHours.round()} jam / malam',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  alarmActive
                      ? 'Alarm suara aktif pukul ${controller.reminderTime}'
                      : 'Alarm tidur belum diaktifkan',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: fg.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Atur alarm',
            onPressed: controller.loading
                ? null
                : () => _openAndNotify(
                    context,
                    SettingsPage(controller: controller),
                    'Pengaturan disimpan'),
            icon: Icon(
              alarmActive ? Icons.alarm_on_rounded : Icons.alarm_add_rounded,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final week = last7Days(controller.records, DateTime.now());
        return Scaffold(
          appBar: AppBar(
            title: const Text('Pencatat Tidur'),
            actions: [
              IconButton(
                tooltip: 'Pengaturan',
                icon: const Icon(Icons.settings_outlined),
                onPressed: controller.loading
                    ? null
                    : () => _openAndNotify(
                        context,
                        SettingsPage(controller: controller),
                        'Pengaturan disimpan'),
              ),
            ],
          ),
          body: controller.loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    _buildHeroCard(context),
                    const SizedBox(height: 14),
                    if (week.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 32,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.bedtime_outlined,
                                size: 44,
                                color: scheme.primary,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Belum ada catatan 7 hari terakhir',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Tekan tombol + di bawah untuk mulai mencatat tidurmu.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SummaryCard(
                        records: week,
                        targetHours: controller.targetHours,
                      ),
                    const SizedBox(height: 14),
                    ChartCard(
                      records: week,
                      targetHours: controller.targetHours,
                      onDetail: () => _open(
                          context, ChartPage(controller: controller)),
                      onHistory: () => _open(
                          context, HistoryPage(controller: controller)),
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: controller.loading
                ? null
                : () => _openAndNotify(context,
                    InputPage(controller: controller), 'Catatan disimpan'),
            icon: const Icon(Icons.add),
            label: const Text('Catat Tidur'),
          ),
        );
      },
    );
  }
}
