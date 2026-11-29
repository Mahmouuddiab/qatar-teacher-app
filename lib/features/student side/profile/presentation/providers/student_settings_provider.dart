import 'package:flutter_riverpod/flutter_riverpod.dart';

class StudentSettings {
  final String languageCode; // 'en' | 'ar'
  final bool notifications;

  const StudentSettings({this.languageCode = 'en', this.notifications = true});

  StudentSettings copyWith({String? languageCode, bool? notifications}) =>
      StudentSettings(
        languageCode: languageCode ?? this.languageCode,
        notifications: notifications ?? this.notifications,
      );
}

class StudentSettingsNotifier extends Notifier<StudentSettings> {
  @override
  StudentSettings build() => const StudentSettings();
  // TODO: load/save these two values with your local storage.

  void setLanguage(String code) =>
      state = state.copyWith(languageCode: code);

  void setNotifications(bool value) =>
      state = state.copyWith(notifications: value);
}

final studentSettingsProvider =
NotifierProvider<StudentSettingsNotifier, StudentSettings>(
  StudentSettingsNotifier.new,
);