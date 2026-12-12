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
  late final Timer _timer;
  late final AppLifecycleListener _lifecycle;
  ThemeMode? _mode;

  @override
  void initState() {
    super.initState();
    // Untuk mode otomatis: cek tiap menit dan saat aplikasi dibuka lagi.
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _refresh());
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  void _refresh() {
    if (themeController.mode != _mode) setState(() {});
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  ThemeData _theme(Brightness brightness) {
    final light = brightness == Brightness.light;
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF3949AB),
        brightness: brightness,
        primary: light ? const Color(0xFF3949AB) : null,
        secondary: Color(light ? 0xFFFF6F00 : 0xFFFFB74D),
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