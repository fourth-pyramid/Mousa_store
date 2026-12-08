import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'theme_event.freezed.dart';

@freezed
sealed class ThemeEvent with _$ThemeEvent {
  const factory ThemeEvent.modeChanged(ThemeMode mode) = ThemeModeChanged;
  const factory ThemeEvent.toggled() = ThemeToggled;
}
