import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'controllers/sleep_controller.dart';
import 'controllers/theme_controller.dart';
import 'pages/home_page.dart';
import 'services/notification_service.dart';
import 'services/sleep_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await themeController.load();
  final controller =
      SleepController(SleepStorage(), notifications: NotificationService())
        ..load();
  runApp(SleepApp(controller: controller));
}

class SleepApp extends StatefulWidget {
  const SleepApp({super.key, required this.controller});

  final SleepController controller;

  @override
  State<SleepApp> createState() => _SleepAppState();
}

class _SleepAppState extends State<SleepApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;
  ThemeMode? _mode;
  bool _alarmDialogOpen = false;

  @override
  void initState() {
    super.initState();
    // Untuk mode otomatis: cek tiap menit dan saat aplikasi dibuka lagi.
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _refresh());
    _lifecycle = AppLifecycleListener(onResume: _refresh);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkRingingAlarm());
  }

  void _refresh() {
    if (themeController.mode != _mode) setState(() {});
    _checkRingingAlarm();
  }

  Future<void> _checkRingingAlarm() async {
    if (_alarmDialogOpen || !NotificationService.isAndroid) return;
    if (!await NotificationService.isRinging()) return;
    final ctx = _navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    _alarmDialogOpen = true;
    await showDialog<void>(
      context: ctx,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.alarm, size: 36),
        title: const Text('Alarm Tidur'),
        content: const Text(
          'Waktunya tidur! Ketuk Matikan Alarm untuk berhenti.',
        ),
        actions: [
          FilledButton(
            onPressed: () async {
              await NotificationService.stopAlarm();
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Matikan Alarm'),
          ),
        ],
      ),
    );
    _alarmDialogOpen = false;
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  ThemeData _theme(Brightness brightness) {
    final light = brightness == Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF3949AB),
      brightness: brightness,
      primary: light ? const Color(0xFF3949AB) : const Color(0xFF8C9EFF),
      secondary: Color(light ? 0xFFFF6F00 : 0xFFFFB74D),
    );
    final surfaceBg = light ? const Color(0xFFF4F6FB) : const Color(0xFF0E1220);
    final cardBg = light ? Colors.white : const Color(0xFF171D30);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: surfaceBg,
      appBarTheme: AppBarTheme(
        backgroundColor: surfaceBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: light ? 0.5 : 0.25),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        _mode = themeController.mode;
        return MaterialApp(
          navigatorKey: _navigatorKey,
          title: 'Pencatat Tidur',
          debugShowCheckedModeBanner: false,
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode: _mode,
          locale: const Locale('id', 'ID'),
          supportedLocales: const [Locale('id', 'ID')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          // Time picker selalu format 24 jam.
          builder: (context, child) => MediaQuery(
            data:
                MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
            child: child!,
          ),
          home: HomePage(controller: widget.controller),
        );
      },
    );
  }
}