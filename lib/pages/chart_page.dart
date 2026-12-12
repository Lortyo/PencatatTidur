import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../controllers/sleep_controller.dart';
import '../models/sleep_record.dart';
import '../utils/date_text.dart';
import '../utils/sleep_calculator.dart';
import '../widgets/sleep_chart.dart';
import '../widgets/summary_card.dart';

class ChartPage extends StatefulWidget {
  const ChartPage({super.key, required this.controller});

  final SleepController controller;

  @override
  State<ChartPage> createState() => _ChartPageState();
}

class _ChartPageState extends State<ChartPage> {
  final _pages = PageController();
  int _week = 0; // 0 = minggu ini, 1 = minggu lalu, dst.

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  DateTime _endOf(int week) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day - 7 * week);
  }

  /// Jumlah minggu dari catatan tertua sampai hari ini.
  int get _weekCount {
    final records = widget.controller.records;
    if (records.isEmpty) return 1;
    final today = _endOf(0);
    final oldest = records.last.date;
    final days = DateTime.utc(today.year, today.month, today.day)
        .difference(DateTime.utc(oldest.year, oldest.month, oldest.day))
        .inDays;
    return max(0, days) ~/ 7 + 1;
  }

  void _goTo(int week) => _pages.animateToPage(
        week,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );

  String _rangeLabel(int week) {
    final end = _endOf(week);
    final start = DateTime(end.year, end.month, end.day - 6);
    final short = DateFormat('d MMM', 'id_ID');
    return '${short.format(start)} - ${short.format(end)} ${end.year}';
  }

  Widget _stat(IconData icon, String title, String value) => Card(
        child: ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(value),
        ),
      );

  String _describe(SleepRecord r) =>
      '${formatDate(r.date)} (${formatDuration(r.durationMinutes)})';

  /// Selisih rata-rata durasi dengan minggu sebelumnya.
  String _compare(List<SleepRecord> current, List<SleepRecord> previous) {
    if (previous.isEmpty) return 'Belum ada data pembanding';
    final diff = averageMinutes(current) - averageMinutes(previous);
    if (diff == 0) return 'Sama dengan minggu sebelumnya';
    final direction = diff > 0 ? 'Lebih lama' : 'Lebih singkat';
    return '$direction ${formatDuration(diff.abs())} per malam';
  }

  Widget _weekView(int week) {
    final all = widget.controller.records;
    final target = widget.controller.targetHours;
    final records = last7Days(all, _endOf(week));
    final sorted = [...records]
      ..sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));

    // Simpangan baku durasi: makin kecil, makin konsisten.
    var deviation = 0;
    if (records.isNotEmpty) {
      final mean = totalMinutes(records) / records.length;
      final variance = records
              .map((r) => pow(r.durationMinutes - mean, 2))
              .reduce((a, b) => a + b) /
          records.length;
      deviation = sqrt(variance).round();
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 32, 12, 12),
            child: SleepChart(
              records: records,
              targetHours: target,
              endDate: _endOf(week),
              height: 260,
            ),
          ),
        ),
        if (records.isEmpty)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Text('Tidak ada catatan di minggu ini',
                textAlign: TextAlign.center),
          )
        else ...[
          SummaryCard(records: records, targetHours: target),
          _stat(Icons.compare_arrows, 'Dibanding minggu sebelumnya',
              _compare(records, last7Days(all, _endOf(week + 1)))),
          _stat(Icons.thumb_up_outlined, 'Hari terbaik',
              _describe(sorted.last)),
          _stat(Icons.thumb_down_outlined, 'Hari terburuk',
              _describe(sorted.first)),
          _stat(Icons.timeline, 'Konsistensi durasi', '± $deviation menit'),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Grafik Tidur')),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final count = _weekCount;
          return Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Minggu sebelumnya',
                    icon: const Icon(Icons.chevron_left),
                    onPressed:
                        _week < count - 1 ? () => _goTo(_week + 1) : null,
                  ),
                  Expanded(
                    child: Text(
                      _rangeLabel(_week),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Minggu berikutnya',
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _week > 0 ? () => _goTo(_week - 1) : null,
                  ),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  reverse: true, // geser ke kanan = minggu yang lebih lama
                  itemCount: count,
                  onPageChanged: (week) => setState(() => _week = week),
                  itemBuilder: (context, week) => _weekView(week),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}