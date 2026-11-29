import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds the current [ThemeMode] and lets the user switch light / dark.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system);

  void toggle(Brightness current) =>
      emit(current == Brightness.dark ? ThemeMode.light : ThemeMode.dark);
}
