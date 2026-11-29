import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_cubit.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/auth/presentation/pages/sign_up_page.dart';
import '../../features/chat/domain/chat_user.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/chat/presentation/pages/users_page.dart';
import 'go_router_refresh_stream.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const chat = '/chat/:userId';

  static String chatPath(String userId) => '/chat/$userId';
}

/// Builds the router. Signed-out users only see auth pages; signed-in users
/// are sent away from them.
GoRouter createRouter(AuthCubit auth) => GoRouter(
  initialLocation: AppRoutes.home,
  refreshListenable: GoRouterRefreshStream(auth.stream),
  redirect: (context, state) {
    final onAuthPage =
        state.matchedLocation == AppRoutes.signIn ||
        state.matchedLocation == AppRoutes.signUp;
    if (!auth.isSignedIn) return onAuthPage ? null : AppRoutes.signIn;
    if (onAuthPage) return AppRoutes.home;
    return null;
  },
  routes: [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const UsersPage(),
    ),
    GoRoute(
      path: AppRoutes.chat,
      redirect: (context, state) =>
          state.extra is ChatUser ? null : AppRoutes.home,
      builder: (context, state) => ChatPage(other: state.extra! as ChatUser),
    ),
    GoRoute(
      path: AppRoutes.signIn,
      builder: (context, state) => const SignInPage(),
    ),
    GoRoute(
      path: AppRoutes.signUp,
      builder: (context, state) => const SignUpPage(),
    ),
  ],
);
