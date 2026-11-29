import '../../features/auth/presentation/bloc/auth_cubit.dart';
import '../../features/chat/domain/chat_repository.dart';
import '../di/injection.dart';
import '../push/push_service.dart';

/// Goes offline and unregisters push for this device, then signs out.
/// These writes must happen while still signed in.
Future<void> signOutEverywhere(AuthCubit auth) async {
  final id = auth.state?.id;
  if (id != null) {
    await Future.wait([
      getIt<ChatRepository>().setPresence(id, online: false),
      getIt<PushService>().stop(id).catchError((Object _) {}),
    ]);
  }
  await auth.signOut();
}
