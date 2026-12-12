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

  @override
  Widget build(BuildContext context) {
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
                icon: const Icon(Icons.settings),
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
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                  children: [
                    if (week.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                          'Belum ada catatan 7 hari terakhir',
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      SummaryCard(
                        records: week,
                        targetHours: controller.targetHours,
                      ),
                    const SizedBox(height: 12),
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
          floatingActionButton: FloatingActionButton(
            onPressed: controller.loading
                ? null
                : () => _openAndNotify(context,
                    InputPage(controller: controller), 'Catatan disimpan'),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}