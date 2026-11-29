import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/firebase_auth_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_cubit.dart';
import '../../features/auth/presentation/bloc/auth_form_cubit.dart';
import '../../features/chat/data/firestore_chat_repository.dart';
import '../../features/chat/domain/chat_repository.dart';
import '../../features/chat/presentation/bloc/users_cubit.dart';
import '../media/image_picker_service.dart';
import '../theme/theme_cubit.dart';

/// Global service locator.
final GetIt getIt = GetIt.instance;

/// Registers app dependencies. Pass fakes in tests to avoid touching Firebase.
Future<void> configureDependencies({
  AuthRepository? authRepository,
  ChatRepository? chatRepository,
  ImagePickerService? imagePicker,
}) async {
  getIt
    ..registerFactory<ThemeCubit>(ThemeCubit.new)
    ..registerLazySingleton<AuthRepository>(
      () => authRepository ?? FirebaseAuthRepository(FirebaseAuth.instance),
    )
    ..registerLazySingleton<ChatRepository>(
      () =>
          chatRepository ??
          FirestoreChatRepository(
            FirebaseFirestore.instance,
            FirebaseStorage.instance,
          ),
    )
    ..registerLazySingleton<ImagePickerService>(
      () => imagePicker ?? DeviceImagePickerService(),
    )
    ..registerLazySingleton<AuthCubit>(() => AuthCubit(getIt()))
    ..registerFactory<AuthFormCubit>(() => AuthFormCubit(getIt()))
    ..registerFactory<UsersCubit>(() => UsersCubit(getIt()));
}
