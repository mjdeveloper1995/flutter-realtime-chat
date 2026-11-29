import 'package:flutter_realtime_chat/features/chat/domain/chat_user.dart';
import 'package:flutter_realtime_chat/features/chat/presentation/presence_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

void main() {
  final now = DateTime(2026, 11, 29, 18);
  ChatUser seen(DateTime? at, {bool online = false}) =>
      ChatUser(id: '1', name: 'A', email: '', online: online, lastSeen: at);

  // intl may use a narrow no-break space before AM/PM, so build times with it.
  String t(DateTime d) => DateFormat.jm().format(d);

  test('presence text', () {
    expect(presenceText(seen(null, online: true), now: now), 'Online');
    expect(presenceText(seen(null), now: now), 'Offline');
    expect(
      presenceText(seen(now.subtract(const Duration(seconds: 20))), now: now),
      'Last seen just now',
    );
    expect(
      presenceText(seen(now.subtract(const Duration(minutes: 5))), now: now),
      'Last seen 5 min ago',
    );
    expect(
      presenceText(seen(DateTime(2026, 11, 29, 9, 15)), now: now),
      'Last seen today at ${t(DateTime(2026, 11, 29, 9, 15))}',
    );
    expect(
      presenceText(seen(DateTime(2026, 11, 28, 21, 15)), now: now),
      'Last seen yesterday at ${t(DateTime(2026, 11, 28, 21, 15))}',
    );
    expect(
      presenceText(seen(DateTime(2026, 11, 20, 9)), now: now),
      'Last seen Nov 20',
    );
  });
}
