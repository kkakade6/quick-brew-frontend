import 'package:intl/intl.dart';

String formatPublishedAt(String iso) {
  final dt = DateTime.tryParse(iso)?.toLocal();
  if (dt == null) return '';
  final date = DateFormat('MMM d, y').format(dt);   // e.g., Aug 28, 2025
  final time = DateFormat('h:mm a').format(dt);     // e.g., 6:45 PM
  return '$date · $time';
}
