import 'package:get_it/get_it.dart';

import '../theme/theme_cubit.dart';

/// Global service locator. Features register their data sources,
/// repositories and use cases here as they are added.
final GetIt getIt = GetIt.instance;

Future<void> configureDependencies() async {
  getIt.registerFactory<ThemeCubit>(ThemeCubit.new);
}
