import 'package:flutter/material.dart';

import '../controllers/sleep_controller.dart';
import '../models/sleep_record.dart';
import '../utils/date_text.dart';
import '../utils/sleep_calculator.dart';

class InputPage extends StatefulWidget {
  const InputPage({super.key, required this.controller, this.record});

  final SleepController controller;
  final SleepRecord? record; // diisi kalau mode edit

  @override
  State<InputPage> createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  late DateTime _date;
  TimeOfDay? _bed;
  TimeOfDay? _wake;
  int _quality = 0;
  bool _prefilled = false;
  String? _error;

  bool get _editing => widget.record != null;

  @override
  void initState() {
    super.initState();
    _date = widget.record?.date ?? DateUtils.dateOnly(DateTime.now());
    _fill(widget.record ?? widget.controller.recordOn(_date));
  }

  /// Menampilkan data lama kalau tanggalnya sudah punya catatan.
  void _fill(SleepRecord? record) {
    if (record != null) {
      _bed = TimeOfDay.fromDateTime(record.bedtime);
      _wake = TimeOfDay.fromDateTime(record.waketime);
      _quality = record.quality;
      _prefilled = true;
    } else if (_prefilled) {
      _bed = null;
      _wake = null;
      _quality = 0;
      _prefilled = false;
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _date = picked;
      if (!_editing) _fill(widget.controller.recordOn(picked));
    });
  }

  Future<void> _pickTime({required bool isBed}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime:
          (isBed ? _bed : _wake) ?? TimeOfDay(hour: isBed ? 22 : 6, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isBed) {
        _bed = picked;
      } else {
        _wake = picked;
      }
    });
  }

  void _showError(String message) => setState(() => _error = message);

  Future<void> _save() async {
    final bed = _bed;
    final wake = _wake;
    if (bed == null || wake == null) {
      _showError('Pilih jam tidur dan jam bangun');
      return;
    }
    if (bed == wake) {
      _showError('Jam bangun harus berbeda dari jam tidur');
      return;
    }
    if (_quality == 0) {
      _showError('Beri rating kualitas tidur');
      return;
    }

    final original = widget.record;
    final sameAsOriginal =
        original != null && DateUtils.isSameDay(original.date, _date);
    if (!sameAsOriginal && widget.controller.recordOn(_date) != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: const Text(
            'Sudah ada catatan untuk tanggal ini. Timpa data lama?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Timpa'),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }

    final times = buildSleepTimes(_date, bed, wake);
    await widget.controller.save(
      date: _date,
      bedtime: times.bedtime,
      waketime: times.waketime,
      quality: _quality,
    );
    // Tanggal dipindah saat edit: hapus catatan di tanggal lama.
    if (original != null && !sameAsOriginal) {
      await widget.controller.delete(original.id);
    }
    if (mounted) Navigator.pop(context, true);
  }

  Widget _field(IconData icon, String label, String value, VoidCallback onTap) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: scheme.primary),
          ),
          title: Text(label),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bed = _bed;
    final wake = _wake;
    var duration = '-';
    if (bed != null && wake != null && bed != wake) {
      final times = buildSleepTimes(_date, bed, wake);
      duration = formatDuration(
        times.waketime.difference(times.bedtime).inMinutes,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Ubah Catatan' : 'Catat Tidur')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(Icons.event_rounded, 'Tanggal', formatDate(_date), _pickDate),
            _field(
              Icons.bedtime_rounded,
              'Jam Tidur',
              bed?.format(context) ?? 'Pilih',
              () => _pickTime(isBed: true),
            ),
            _field(
              Icons.wb_sunny_rounded,
              'Jam Bangun',
              wake?.format(context) ?? 'Pilih',
              () => _pickTime(isBed: false),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.timelapse_rounded, color: scheme.primary),
                  const SizedBox(width: 10),
                  Text(
                    'Durasi: $duration',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                child: Column(
                  children: [
                    Text(
                      'Kualitas tidur',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 1; i <= 5; i++)
                          IconButton(
                            key: Key('star$i'),
                            tooltip: '$i bintang',
                            iconSize: 36,
                            color: scheme.secondary,
                            icon: Icon(
                              i <= _quality
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                            ),
                            onPressed: () => setState(() => _quality = i),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.error),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              key: const Key('saveButton'),
              onPressed: _save,
              child: const Text('Simpan'),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
          ],
        ),
      ),
    );
  }
}
