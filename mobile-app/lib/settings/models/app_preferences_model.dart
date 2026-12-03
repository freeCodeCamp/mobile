import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_preferences_model.freezed.dart';

@freezed
abstract class AppPreferences with _$AppPreferences {
  const factory AppPreferences({@Default(false) bool dailyReminder}) =
      _AppPreferences;
}
