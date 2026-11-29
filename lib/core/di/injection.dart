import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/firebase_auth_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_cubit.dart';
import '../../features/auth/presentation/bloc/auth_form_cubit.dart';
import '../theme/theme_cubit.dart';

/// Global service locator. Features register their data sources,
/// repositories and use cases here as they are added.
final GetIt getIt = GetIt.instance;

/// Registers app dependencies. Pass [authRepository] in tests to avoid
/// touching Firebase.
Future<void> configureDependencies({AuthRepository? authRepository}) async {
  getIt
    ..registerFactory<ThemeCubit>(ThemeCubit.new)
    ..registerLazySingleton<AuthRepository>(
      () => authRepository ?? FirebaseAuthRepository(FirebaseAuth.instance),
    )
    ..registerLazySingleton<AuthCubit>(() => AuthCubit(getIt()))
    ..registerFactory<AuthFormCubit>(() => AuthFormCubit(getIt()));
}
