import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_app/core/services/theme_service.dart';
import 'package:test_app/features/profile/domain/repositories/profile_repository.dart';

// Events
abstract class SettingsEvent extends Equatable {
  const SettingsEvent();
  @override
  List<Object?> get props => [];
}

class LoadSettingsEvent extends SettingsEvent {
  const LoadSettingsEvent();
}

class ChangeThemeEvent extends SettingsEvent {
  const ChangeThemeEvent(this.themeMode);
  final ThemeMode themeMode;
  @override
  List<Object?> get props => [themeMode];
}

class ChangeLanguageEvent extends SettingsEvent {
  const ChangeLanguageEvent(this.language);
  final String language;
  @override
  List<Object?> get props => [language];
}

class ToggleNotificationsEvent extends SettingsEvent {
  const ToggleNotificationsEvent(this.enabled);
  final bool enabled;
  @override
  List<Object?> get props => [enabled];
}

class ToggleAutoSyncEvent extends SettingsEvent {
  const ToggleAutoSyncEvent(this.enabled);
  final bool enabled;
  @override
  List<Object?> get props => [enabled];
}

class ToggleMobileDataSyncEvent extends SettingsEvent {
  const ToggleMobileDataSyncEvent(this.enabled);
  final bool enabled;
  @override
  List<Object?> get props => [enabled];
}

class ToggleDevModeEvent extends SettingsEvent {
  const ToggleDevModeEvent(this.enabled);
  final bool enabled;
  @override
  List<Object?> get props => [enabled];
}

// State
class SettingsState extends Equatable {
  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.language = 'English',
    this.notificationsEnabled = true,
    this.autoSyncEnabled = true,
    this.syncMobileData = true,
    this.devModeEnabled = false,
    this.lastLogin = 'Today, 08:30 AM',
    this.appVersion = '1.0.0 (1)',
  });
  final ThemeMode themeMode;
  final String language;
  final bool notificationsEnabled;
  final bool autoSyncEnabled;
  final bool syncMobileData;
  final bool devModeEnabled;
  final String lastLogin;
  final String appVersion;

  SettingsState copyWith({
    ThemeMode? themeMode,
    String? language,
    bool? notificationsEnabled,
    bool? autoSyncEnabled,
    bool? syncMobileData,
    bool? devModeEnabled,
    String? lastLogin,
    String? appVersion,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      autoSyncEnabled: autoSyncEnabled ?? this.autoSyncEnabled,
      syncMobileData: syncMobileData ?? this.syncMobileData,
      devModeEnabled: devModeEnabled ?? this.devModeEnabled,
      lastLogin: lastLogin ?? this.lastLogin,
      appVersion: appVersion ?? this.appVersion,
    );
  }

  @override
  List<Object?> get props => [
    themeMode,
    language,
    notificationsEnabled,
    autoSyncEnabled,
    syncMobileData,
    devModeEnabled,
    lastLogin,
    appVersion,
  ];
}

// Bloc
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc({required this.repository, required this.themeService})
    : super(const SettingsState()) {
    on<LoadSettingsEvent>(_onLoadSettings);
    on<ChangeThemeEvent>(_onChangeTheme);
    on<ChangeLanguageEvent>(_onChangeLanguage);
    on<ToggleNotificationsEvent>(_onToggleNotifications);
    on<ToggleAutoSyncEvent>(_onToggleAutoSync);
    on<ToggleMobileDataSyncEvent>(_onToggleMobileDataSync);
    on<ToggleDevModeEvent>(_onToggleDevMode);
  }
  final ProfileRepository repository;
  final ThemeService themeService;

  Future<void> _onLoadSettings(
    LoadSettingsEvent event,
    Emitter<SettingsState> emit,
  ) async {
    final themeStr = await repository.getThemeMode();
    final lang = await repository.getLanguage();
    final dev = await repository.getDevMode();
    final notif = await repository.getNotificationsEnabled();
    final auto = await repository.getAutoSyncEnabled();
    final mobile = await repository.getSyncMobileData();

    var mode = ThemeMode.system;
    if (themeStr == 'dark') mode = ThemeMode.dark;
    if (themeStr == 'light') mode = ThemeMode.light;

    emit(
      state.copyWith(
        themeMode: mode,
        language: lang,
        devModeEnabled: dev,
        notificationsEnabled: notif,
        autoSyncEnabled: auto,
        syncMobileData: mobile,
      ),
    );
  }

  Future<void> _onChangeTheme(
    ChangeThemeEvent event,
    Emitter<SettingsState> emit,
  ) async {
    var str = 'system';
    if (event.themeMode == ThemeMode.dark) str = 'dark';
    if (event.themeMode == ThemeMode.light) str = 'light';
    await repository.setThemeMode(str);
    await themeService.updateThemeMode(event.themeMode);
    emit(state.copyWith(themeMode: event.themeMode));
  }

  Future<void> _onChangeLanguage(
    ChangeLanguageEvent event,
    Emitter<SettingsState> emit,
  ) async {
    await repository.setLanguage(event.language);
    emit(state.copyWith(language: event.language));
  }

  Future<void> _onToggleNotifications(
    ToggleNotificationsEvent event,
    Emitter<SettingsState> emit,
  ) async {
    await repository.setNotificationsEnabled(event.enabled);
    emit(state.copyWith(notificationsEnabled: event.enabled));
  }

  Future<void> _onToggleAutoSync(
    ToggleAutoSyncEvent event,
    Emitter<SettingsState> emit,
  ) async {
    await repository.setAutoSyncEnabled(event.enabled);
    emit(state.copyWith(autoSyncEnabled: event.enabled));
  }

  Future<void> _onToggleMobileDataSync(
    ToggleMobileDataSyncEvent event,
    Emitter<SettingsState> emit,
  ) async {
    await repository.setSyncMobileData(event.enabled);
    emit(state.copyWith(syncMobileData: event.enabled));
  }

  Future<void> _onToggleDevMode(
    ToggleDevModeEvent event,
    Emitter<SettingsState> emit,
  ) async {
    await repository.setDevMode(event.enabled);
    emit(state.copyWith(devModeEnabled: event.enabled));
  }
}
