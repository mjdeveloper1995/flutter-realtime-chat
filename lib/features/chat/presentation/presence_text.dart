import 'package:intl/intl.dart';

import '../domain/chat_user.dart';

/// "Online", "Last seen 5 min ago", "Last seen yesterday at 9:15 PM"…
String presenceText(ChatUser user, {DateTime? now}) {
  if (user.online) return 'Online';
  final seen = user.lastSeen;
  if (seen == null) return 'Offline';
  final current = now ?? DateTime.now();
  final diff = current.difference(seen);
  if (diff.inMinutes < 1) return 'Last seen just now';
  if (diff.inMinutes < 60) return 'Last seen ${diff.inMinutes} min ago';
  final today = DateTime(current.year, current.month, current.day);
  final day = DateTime(seen.year, seen.month, seen.day);
  final time = DateFormat.jm().format(seen);
  if (day == today) return 'Last seen today at $time';
  if (today.difference(day).inDays == 1) return 'Last seen yesterday at $time';
  return 'Last seen ${DateFormat.MMMd().format(seen)}';
}
