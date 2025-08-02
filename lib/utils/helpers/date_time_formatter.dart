// lib/utils/helpers/date_time_formatter.dart
import 'package:intl/intl.dart';

/// Formats a [Duration] into a "mm:ss" string.
String formatDuration(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

/// You can add other date/time formatting functions here in the future.
/// For example:
String formatDate(DateTime date) {
  return DateFormat('yyyy-MM-dd', 'ar').format(date);
}
