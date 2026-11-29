import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../bloc/users_cubit.dart';
import '../../domain/chat_repository.dart';
import '../presence_text.dart';
import '../widgets/user_avatar.dart';

/// Home screen: everyone you can chat with.
class UsersPage extends StatelessWidget {
  const UsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final me = context.read<AuthCubit>().state;
    return BlocProvider(
      create: (_) => getIt<UsersCubit>()..load(me?.id ?? ''),
      child: const _UsersView(),
    );
  }
}

class _UsersView extends StatelessWidget {
  const _UsersView();

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final name = context.select((AuthCubit c) => c.state?.name) ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, $name 👋', key: const Key('greeting')),
        actions: [
          IconButton(
            key: const Key('themeToggle'),
            tooltip: 'Toggle theme',
            icon: Icon(
              brightness == Brightness.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () => context.read<ThemeCubit>().toggle(brightness),
          ),
          IconButton(
            key: const Key('signOut'),
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final auth = context.read<AuthCubit>();
              final id = auth.state?.id;
              if (id != null) {
                await getIt<ChatRepository>().setPresence(id, online: false);
              }
              await auth.signOut();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              key: const Key('userSearch'),
              decoration: const InputDecoration(
                hintText: 'Search people',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: context.read<UsersCubit>().search,
            ),
          ),
          Expanded(
            child: BlocBuilder<UsersCubit, UsersState>(
              builder: (context, state) {
                if (state.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                final users = state.visible;
                if (users.isEmpty) {
                  return const _EmptyState();
                }
                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, i) {
                    final user = users[i];
                    return ListTile(
                      leading: UserAvatar(
                        initials: user.initials,
                        online: user.online,
                      ),
                      title: Text(user.name),
                      subtitle: Text(presenceText(user)),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push(
                        AppRoutes.chatPath(user.id),
                        extra: user,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Text(
          'No one here yet.\nCreate a second account to start chatting.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
