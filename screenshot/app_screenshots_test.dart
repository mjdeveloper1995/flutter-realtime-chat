// Renders the real app screens with demo data into docs/screenshots/.
//
//   flutter test screenshot --update-goldens
//
// Not part of the normal test run (it lives outside test/).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_realtime_chat/app.dart';
import 'package:flutter_realtime_chat/core/di/injection.dart';
import 'package:flutter_realtime_chat/core/media/network_image.dart';
import 'package:flutter_realtime_chat/core/push/push_service.dart';
import 'package:flutter_realtime_chat/core/theme/theme_cubit.dart';
import 'package:flutter_realtime_chat/features/auth/domain/app_user.dart';
import 'package:flutter_realtime_chat/features/chat/domain/chat_user.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/helpers/fake_auth_repository.dart';
import '../test/helpers/fake_chat_repository.dart';
import '../test/helpers/fake_image_picker.dart';
import '../test/helpers/fake_push_service.dart';

const _phone = Size(390, 844);
const _chatId = 'asha_me';

Future<void> _loadFonts() async {
  final flutterRoot =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.parent.path;
  final fonts = '$flutterRoot/bin/cache/artifacts/material_fonts';
  Future<ByteData> read(String path) async =>
      ByteData.sublistView(await File(path).readAsBytes());

  final roboto = FontLoader('Roboto');
  for (final w in ['Regular', 'Medium', 'Bold']) {
    roboto.addFont(read('$fonts/Roboto-$w.ttf'));
  }
  await roboto.load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(read('$fonts/MaterialIcons-Regular.otf'))).load();
  const emoji = '/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf';
  if (File(emoji).existsSync()) {
    await (FontLoader('NotoColorEmoji')..addFont(read(emoji))).load();
  }
}

void main() {
  late FakeChatRepository chats;
  late FakePushService push;
  final now = DateTime.now();
  DateTime ago(Duration d) => now.subtract(d);

  setUpAll(() async {
    await _loadFonts();
    final photo = await File('screenshot/assets/photo.png').readAsBytes();
    networkImageProvider = (_) => MemoryImage(photo);
  });

  setUp(() async {
    await getIt.reset();
    push = FakePushService();
    chats = FakeChatRepository(
      users: [
        const ChatUser(
          id: 'asha',
          name: 'Asha Patel',
          email: 'asha@example.com',
          online: true,
        ),
        ChatUser(
          id: 'ravi',
          name: 'Ravi Kumar',
          email: 'ravi@example.com',
          lastSeen: ago(const Duration(minutes: 5)),
        ),
        const ChatUser(
          id: 'arjun',
          name: 'Arjun Mehta',
          email: 'arjun@example.com',
          online: true,
        ),
        ChatUser(
          id: 'neha',
          name: 'Neha Shah',
          email: 'neha@example.com',
          lastSeen: DateTime(now.year, now.month, now.day - 1, 21, 15),
        ),
        ChatUser(
          id: 'priya',
          name: 'Priya Desai',
          email: 'priya@example.com',
          lastSeen: ago(const Duration(hours: 2)),
        ),
      ],
    );
    final t = ago(const Duration(minutes: 12));
    chats
      ..seedMessage(
        _chatId,
        senderId: 'asha',
        sentAt: t,
        text: 'Hi Mayur! Can you build our MVP with live chat? 🚀',
      )
      ..seedMessage(
        _chatId,
        senderId: 'me',
        sentAt: t.add(const Duration(minutes: 1)),
        text:
            'Absolutely. Flutter + Firebase, Android and iOS from one codebase.',
      )
      ..seedMessage(
        _chatId,
        senderId: 'asha',
        sentAt: t.add(const Duration(minutes: 2)),
        text: 'Love it. Typing indicators and read receipts too?',
      )
      ..seedMessage(
        _chatId,
        senderId: 'me',
        sentAt: t.add(const Duration(minutes: 3)),
        text: 'Already built in. Here is a quick mockup 👇',
      )
      ..seedMessage(
        _chatId,
        senderId: 'me',
        sentAt: t.add(const Duration(minutes: 4)),
        imageUrl: 'https://example.com/mockup.png',
      )
      ..seedMessage(
        _chatId,
        senderId: 'asha',
        sentAt: t.add(const Duration(minutes: 6)),
        text: 'Wow, this looks great! 😍',
      )
      ..seedMessage(
        _chatId,
        senderId: 'me',
        sentAt: t.add(const Duration(minutes: 7)),
        text: 'Push notifications are on too, so you never miss a message.',
      )
      ..seedLastRead(_chatId, 'asha', t.add(const Duration(minutes: 6)));
  });

  Future<void> configure({AppUser? user}) => configureDependencies(
    authRepository: FakeAuthRepository(user: user),
    chatRepository: chats,
    imagePicker: FakeImagePicker(),
    pushService: push,
  );

  const me = AppUser(
    id: 'me',
    email: 'mayur@example.com',
    displayName: 'Mayur',
  );

  Future<void> pumpApp(WidgetTester tester, {bool dark = false}) async {
    tester.view
      ..physicalSize = _phone * 3
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ChatApp());
    await tester.pumpAndSettle();
    if (dark) {
      final ctx = tester.element(find.byType(Scaffold).first);
      ctx.read<ThemeCubit>().toggle(Brightness.light);
      await tester.pumpAndSettle();
    }
  }

  Future<void> openChat(WidgetTester tester) async {
    await tester.tap(find.text('Asha Patel'));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> shoot(String name) => expectLater(
    find.byType(ChatApp),
    matchesGoldenFile('../docs/screenshots/$name.png'),
  );

  testWidgets('01 sign in', (tester) async {
    await configure();
    await pumpApp(tester);
    await tester.enterText(
      find.byKey(const Key('signIn_email')),
      'mayur@example.com',
    );
    await tester.enterText(find.byKey(const Key('signIn_password')), 'secret1');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await shoot('01_sign_in');
  });

  testWidgets('02 people', (tester) async {
    await configure(user: me);
    await pumpApp(tester);
    await shoot('02_people');
  });

  testWidgets('03 chat', (tester) async {
    await configure(user: me);
    await pumpApp(tester);
    await openChat(tester);
    await chats.setTyping(
      chatId: _chatId,
      members: const ['me', 'asha'],
      userId: 'asha',
      typing: true,
    );
    await tester.pumpAndSettle();
    await shoot('03_chat');
  });

  testWidgets('04 chat dark', (tester) async {
    await configure(user: me);
    await pumpApp(tester, dark: true);
    await openChat(tester);
    await shoot('04_chat_dark');
  });

  testWidgets('05 people dark with notification', (tester) async {
    await configure(user: me);
    await pumpApp(tester, dark: true);
    push.foregroundController.add(
      const ChatPush(
        chatId: 'me_ravi',
        senderId: 'ravi',
        title: 'Ravi Kumar',
        body: 'Are you free for a quick call?',
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await shoot('05_people_dark_push');
  });
}
