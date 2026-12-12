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
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            _field(Icons.event, 'Tanggal', formatDate(_date), _pickDate),
            _field(
              Icons.bedtime,
              'Jam Tidur',
              bed?.format(context) ?? 'Pilih',
              () => _pickTime(isBed: true),
            ),
            _field(
              Icons.wb_sunny,
              'Jam Bangun',
              wake?.format(context) ?? 'Pilih',
              () => _pickTime(isBed: false),
            ),
            const SizedBox(height: 16),
            Text(
              'Durasi: $duration',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            const Text('Kualitas tidur', textAlign: TextAlign.center),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    key: Key('star$i'),
                    tooltip: '$i bintang',
                    iconSize: 36,
                    color: Theme.of(context).colorScheme.secondary,
                    icon: Icon(i <= _quality ? Icons.star : Icons.star_border),
                    onPressed: () => setState(() => _quality = i),
                  ),
              ],
            ),
            if (_error != null)
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('saveButton'),
              onPressed: _save,
              child: const Text('Simpan'),
            ),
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
