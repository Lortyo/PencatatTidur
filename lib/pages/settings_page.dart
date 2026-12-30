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
          content: Text('Izin notifikasi ditolak, alarm dimatikan'),
        ),
      );
      return;
    }
    Navigator.pop(context, true);
  }

  Future<void> _testAlarm() async {
    await NotificationService.testAlarm();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Alarm berbunyi, ketuk notifikasi untuk mematikan'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.flag_rounded, size: 20, color: scheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Target Tidur',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${_target.round()} jam',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Slider(
                    value: _target,
                    min: 4,
                    max: 12,
                    divisions: 8,
                    label: '${_target.round()} jam',
                    onChanged: (value) => setState(() => _target = value),
                  ),
                  Text(
                    'Target kamu: ${_target.round()} jam per malam',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.alarm_rounded, size: 20, color: scheme.primary),
                      const SizedBox(width: 8),
                      Text(
                        'Alarm Tidur',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Aktifkan alarm suara'),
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
                    leading: const Icon(Icons.schedule_rounded),
                    title: const Text('Jam alarm'),
                    trailing: Text(
                      _timeText,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onTap: _pickTime,
                  ),
                  if (_reminderEnabled)
                    Text(
                      'Alarm berbunyi setiap hari pada $_timeText',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  if (NotificationService.isAndroid)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _testAlarm,
                        icon: const Icon(Icons.volume_up_rounded),
                        label: const Text('Tes suara alarm'),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Simpan')),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.palette_outlined,
                        size: 20,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Tampilan',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ListenableBuilder(
                      listenable: themeController,
                      builder: (context, _) => SegmentedButton<ThemeChoice>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                              value: ThemeChoice.light, label: Text('Terang')),
                          ButtonSegment(
                              value: ThemeChoice.dark, label: Text('Gelap')),
                          ButtonSegment(
                              value: ThemeChoice.auto, label: Text('Otomatis')),
                        ],
                        selected: {themeController.choice},
                        onSelectionChanged: (value) =>
                            themeController.setChoice(value.first),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Otomatis: gelap pukul 18.00 - 06.00',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
