import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Controls application light/dark theme mode, defaulting to executive dark.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({ThemeMode initialMode = ThemeMode.dark}) : super(initialMode);

  bool get isDark => state == ThemeMode.dark;

  void toggleTheme() {
    emit(isDark ? ThemeMode.light : ThemeMode.dark);
  }
}
