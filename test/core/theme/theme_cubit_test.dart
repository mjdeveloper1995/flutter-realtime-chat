import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_realtime_chat/core/theme/theme_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ThemeCubit', () {
    test('starts with system mode', () {
      expect(ThemeCubit().state, ThemeMode.system);
    });

    blocTest<ThemeCubit, ThemeMode>(
      'switches to light when current brightness is dark',
      build: ThemeCubit.new,
      act: (cubit) => cubit.toggle(Brightness.dark),
      expect: () => [ThemeMode.light],
    );

    blocTest<ThemeCubit, ThemeMode>(
      'switches to dark when current brightness is light',
      build: ThemeCubit.new,
      act: (cubit) => cubit.toggle(Brightness.light),
      expect: () => [ThemeMode.dark],
    );
  });
}
