import 'package:test_app/features/profile/data/models/activity_notification_model.dart';
import 'package:test_app/features/profile/domain/entities/employee_profile.dart';

abstract class ProfileRepository {
  Future<EmployeeProfile> getEmployeeProfile();
  Future<void> updateEmployeeProfile(EmployeeProfile profile);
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
