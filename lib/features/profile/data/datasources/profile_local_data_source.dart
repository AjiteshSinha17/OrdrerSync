import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:test_app/core/constants/storage_constants.dart';
import 'package:test_app/features/profile/data/models/activity_notification_model.dart';
import 'package:test_app/features/profile/data/models/employee_profile_model.dart';

abstract class ProfileLocalDataSource {
  Future<EmployeeProfileModel> getEmployeeProfile();
  Future<void> saveEmployeeProfile(EmployeeProfileModel profile);
  Future<String> getThemeMode();
  Future<void> setThemeMode(String mode);
  Future<String> getLanguage();
  Future<void> setLanguage(String lang);
  Future<bool> getDevMode();
  Future<void> setDevMode(bool enabled);
  Future<bool> getNotificationsEnabled();
  Future<void> setNotificationsEnabled(bool enabled);
  Future<bool> getAutoSyncEnabled();
  Future<void> setAutoSyncEnabled(bool enabled);
  Future<bool> getSyncMobileData();
  Future<void> setSyncMobileData(bool enabled);
  Future<List<ActivityNotificationModel>> getActivityFeed();
  Future<void> addActivityNotification(ActivityNotificationModel notification);
  Future<void> clearActivityFeed();
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  ProfileLocalDataSourceImpl({required this.settingsBox});

  final Box<dynamic> settingsBox;

  @override
  Future<EmployeeProfileModel> getEmployeeProfile() async {
    final raw = settingsBox.get('employee_profile');
    if (raw != null) {
      try {
        final map = jsonDecode(raw.toString()) as Map<String, dynamic>;
        return EmployeeProfileModel.fromJson(map);
      } catch (_) {}
    }
    return EmployeeProfileModel.defaultProfile;
  }

  @override
  Future<void> saveEmployeeProfile(EmployeeProfileModel profile) async {
    await settingsBox.put('employee_profile', jsonEncode(profile.toJson()));
  }

  @override
  Future<String> getThemeMode() async {
    return settingsBox
        .get(StorageConstants.keyThemeMode, defaultValue: 'system')
        .toString();
  }

  @override
  Future<void> setThemeMode(String mode) async {
    await settingsBox.put(StorageConstants.keyThemeMode, mode);
  }

  @override
  Future<String> getLanguage() async {
    return settingsBox
        .get(StorageConstants.keyLanguage, defaultValue: 'English')
        .toString();
  }

  @override
  Future<void> setLanguage(String lang) async {
    await settingsBox.put(StorageConstants.keyLanguage, lang);
  }

  @override
  Future<bool> getDevMode() async {
    final val =
        settingsBox.get(StorageConstants.keyDevMode, defaultValue: false);
    return val is bool ? val : val.toString() == 'true';
  }

  @override
  Future<void> setDevMode(bool enabled) async {
    await settingsBox.put(StorageConstants.keyDevMode, enabled);
  }

  @override
  Future<bool> getNotificationsEnabled() async {
    final val = settingsBox.get(
      StorageConstants.keyNotifications,
      defaultValue: true,
    );
    return val is bool ? val : val.toString() == 'true';
  }

  @override
  Future<void> setNotificationsEnabled(bool enabled) async {
    await settingsBox.put(StorageConstants.keyNotifications, enabled);
  }

  @override
  Future<bool> getAutoSyncEnabled() async {
    final val =
        settingsBox.get(StorageConstants.keyAutoSync, defaultValue: true);
    return val is bool ? val : val.toString() == 'true';
  }

  @override
  Future<void> setAutoSyncEnabled(bool enabled) async {
    await settingsBox.put(StorageConstants.keyAutoSync, enabled);
  }

  @override
  Future<bool> getSyncMobileData() async {
    final val = settingsBox.get(
      StorageConstants.keySyncMobileData,
      defaultValue: true,
    );
    return val is bool ? val : val.toString() == 'true';
  }

  @override
  Future<void> setSyncMobileData(bool enabled) async {
    await settingsBox.put(StorageConstants.keySyncMobileData, enabled);
  }

  @override
  Future<List<ActivityNotificationModel>> getActivityFeed() async {
    final raw = settingsBox.get('activity_feed_list');
    if (raw != null) {
      try {
        final list = jsonDecode(raw.toString()) as List<dynamic>;
        return list
            .map(
              (item) => ActivityNotificationModel.fromJson(
                item as Map<String, dynamic>,
              ),
            )
            .toList();
      } catch (_) {}
    }
    return ActivityNotificationModel.sampleFeed;
  }

  @override
  Future<void> addActivityNotification(
    ActivityNotificationModel notification,
  ) async {
    final feed = await getActivityFeed();
    feed.insert(0, notification);
    final jsonList = feed.map((e) => e.toJson()).toList();
    await settingsBox.put('activity_feed_list', jsonEncode(jsonList));
  }

  @override
  Future<void> clearActivityFeed() async {
    await settingsBox.delete('activity_feed_list');
  }
}
