import 'package:intl/intl.dart';

/// Contoh: Jum, 11 Des 2026
String formatDate(DateTime date) =>
    DateFormat('EEE, d MMM yyyy', 'id_ID').format(date);
