import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';

part 'language_event.freezed.dart';

@freezed
sealed class LanguageEvent with _$LanguageEvent {
  const factory LanguageEvent.loaded() = LanguageLoaded;
  const factory LanguageEvent.changed(Locale locale) = LanguageChanged;
}
