import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection.dart';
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

class _ChatAppState extends State<ChatApp> {
  late final AuthCubit _auth = getIt<AuthCubit>();
  late final GoRouter _router = createRouter(_auth);
  late final StreamSubscription<AppUser?> _profileSync;

  @override
  void initState() {
    super.initState();
    // Keep the signed-in user's public profile in Firestore so others can
    // find them in the user list.
    _saveProfile(_auth.state);
    _profileSync = _auth.stream.listen(_saveProfile);
  }

  void _saveProfile(AppUser? user) {
    if (user == null) return;
    unawaited(
      getIt<ChatRepository>().saveProfile(
        ChatUser(id: user.id, name: user.name, email: user.email),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_profileSync.cancel());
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
        ),
      ),
    );
  }
}
