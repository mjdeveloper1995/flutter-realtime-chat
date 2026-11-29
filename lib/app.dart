import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection.dart';
import 'core/push/active_chat.dart';
import 'core/push/push_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/domain/app_user.dart';
import 'features/auth/presentation/bloc/auth_cubit.dart';
import 'features/chat/domain/chat_repository.dart';
import 'features/chat/domain/chat_user.dart';

class ChatApp extends StatefulWidget {
  const ChatApp({super.key});

  @override
  State<ChatApp> createState() => _ChatAppState();
}

class _ChatAppState extends State<ChatApp> with WidgetsBindingObserver {
  late final AuthCubit _auth = getIt<AuthCubit>();
  late final GoRouter _router = createRouter(_auth);
  late final StreamSubscription<AppUser?> _profileSync;
  late final List<StreamSubscription<ChatPush>> _pushSubs;
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Keep the signed-in user's public profile in Firestore so others can
    // find them in the user list.
    _saveProfile(_auth.state);
    _profileSync = _auth.stream.listen(_saveProfile);

    final push = getIt<PushService>();
    _pushSubs = [
      push.foreground.listen(_showInAppBanner),
      push.opened.listen(_openChat),
    ];
  }

  /// Foreground pushes: show a snackbar unless that chat is already open.
  void _showInAppBanner(ChatPush push) {
    if (getIt<ActiveChat>().value == push.chatId) return;
    _messenger.currentState?.showSnackBar(
      SnackBar(
        content: Text(
          '${push.title ?? 'New message'}: ${push.body ?? ''}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        action: SnackBarAction(label: 'Open', onPressed: () => _openChat(push)),
      ),
    );
  }

  /// Tapped pushes: open the sender's chat.
  Future<void> _openChat(ChatPush push) async {
    if (_auth.state == null) return;
    final sender = await getIt<ChatRepository>().user(push.senderId).first;
    if (sender == null || !mounted) return;
    unawaited(_router.push(AppRoutes.chatPath(sender.id), extra: sender));
  }

  void _saveProfile(AppUser? user) {
    if (user == null) return;
    final repo = getIt<ChatRepository>();
    unawaited(
      repo
          .saveProfile(
            ChatUser(id: user.id, name: user.name, email: user.email),
          )
          .then((_) => repo.setPresence(user.id, online: true)),
    );
    // Push is best-effort: a denied permission or missing APNs setup must
    // never block the app.
    unawaited(
      getIt<PushService>().start(user.id).catchError((Object e) {
        debugPrint('Push setup skipped: $e');
      }),
    );
  }

  /// Online while the app is in the foreground, offline otherwise.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final id = _auth.state?.id;
    if (id == null) return;
    final online = state == AppLifecycleState.resumed;
    if (state == AppLifecycleState.resumed ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(getIt<ChatRepository>().setPresence(id, online: online));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_profileSync.cancel());
    for (final s in _pushSubs) {
      unawaited(s.cancel());
    }
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ThemeCubit>()),
        BlocProvider.value(value: _auth),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, mode) => MaterialApp.router(
          title: 'Realtime Chat',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: mode,
          routerConfig: _router,
          scaffoldMessengerKey: _messenger,
        ),
      ),
    );
  }
}
