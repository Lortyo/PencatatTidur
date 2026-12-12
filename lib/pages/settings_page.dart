import 'package:flutter/material.dart';

import '../controllers/sleep_controller.dart';
import '../services/notification_service.dart';
import '../controllers/theme_controller.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.controller});

  final SleepController controller;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late double _target;
  late bool _reminderEnabled;
  late TimeOfDay _reminderTime;

  @override
  void initState() {
    super.initState();
    _target = widget.controller.targetHours;
    _reminderEnabled = widget.controller.reminderEnabled;
    final parts = widget.controller.reminderTime.split(':');
    _reminderTime = TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  /// Format "HH:mm" untuk disimpan dan ditampilkan.
  String get _timeText =>
      '${_reminderTime.hour.toString().padLeft(2, '0')}:'
      '${_reminderTime.minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked == null || !mounted) return;
    setState(() => _reminderTime = picked);
  }

  Future<void> _save() async {
    final ok = await widget.controller.updateSettings(
      targetHours: _target,
      reminderEnabled: _reminderEnabled,
      reminderTime: _timeText,
    );
    if (!mounted) return;
    if (!ok) {
      setState(() => _reminderEnabled = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Izin notifikasi ditolak, pengingat dimatikan'),
        ),
      );
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Target Tidur', style: theme.textTheme.titleMedium),
          Slider(
            value: _target,
            min: 4,
            max: 12,
            divisions: 8,
            label: '${_target.round()} jam',
            onChanged: (value) => setState(() => _target = value),
          ),
          Text('Target kamu: ${_target.round()} jam per malam'),
          const Divider(height: 32),
          Text('Pengingat', style: theme.textTheme.titleMedium),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Aktifkan pengingat'),
            subtitle: NotificationService.supported
                ? null
                : const Text('Tidak didukung di perangkat ini'),
            value: _reminderEnabled,
            onChanged: NotificationService.supported
                ? (value) => setState(() => _reminderEnabled = value)
                : null,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: _reminderEnabled,
            leading: const Icon(Icons.alarm),
            title: const Text('Jam pengingat'),
            trailing: Text(_timeText, style: theme.textTheme.titleMedium),
            onTap: _pickTime,
          ),
          if (_reminderEnabled) Text('Pengingat pada $_timeText'),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: const Text('Simpan')),
          const Divider(height: 32),
          Text('Tampilan', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          ListenableBuilder(
            listenable: themeController,
            builder: (context, _) => SegmentedButton<ThemeChoice>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                    value: ThemeChoice.light, label: Text('Terang')),
                ButtonSegment(value: ThemeChoice.dark, label: Text('Gelap')),
                ButtonSegment(
                    value: ThemeChoice.auto, label: Text('Otomatis')),
              ],
              selected: {themeController.choice},
              onSelectionChanged: (value) =>
                  themeController.setChoice(value.first),
            ),
          ),
          const SizedBox(height: 8),
          const Text('Otomatis: gelap pukul 18.00 - 06.00'),
        ],
      ),
    );
  }
}
