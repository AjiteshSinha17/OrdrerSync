import 'package:test_app/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:test_app/features/profile/data/models/activity_notification_model.dart';
import 'package:test_app/features/profile/data/models/employee_profile_model.dart';
import 'package:test_app/features/profile/domain/entities/employee_profile.dart';
import 'package:test_app/features/profile/domain/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({required this.localDataSource});
  final ProfileLocalDataSource localDataSource;

  @override
  Future<EmployeeProfile> getEmployeeProfile() async {
    return localDataSource.getEmployeeProfile();
  }

  @override
  Future<void> updateEmployeeProfile(EmployeeProfile profile) async {
    final model = EmployeeProfileModel(
      employeeId: profile.employeeId,
      name: profile.name,
      designation: profile.designation,
      role: profile.role,
      photoUrl: profile.photoUrl,
      email: profile.email,
      phone: profile.phone,
      assignedRegion: profile.assignedRegion,
      shift: profile.shift,
      joinDate: profile.joinDate,
      isOnline: profile.isOnline,
      totalAssignedOrders: profile.totalAssignedOrders,
      completedOrders: profile.completedOrders,
      pendingOrders: profile.pendingOrders,
      todaysDeliveries: profile.todaysDeliveries,
    );
    await localDataSource.saveEmployeeProfile(model);
  }

  @override
  Future<String> getThemeMode() => localDataSource.getThemeMode();

  @override
  Future<void> setThemeMode(String mode) => localDataSource.setThemeMode(mode);

  @override
  Future<String> getLanguage() => localDataSource.getLanguage();

  @override
  Future<void> setLanguage(String lang) => localDataSource.setLanguage(lang);

  @override
  Future<bool> getDevMode() => localDataSource.getDevMode();

  @override
  Future<void> setDevMode(bool enabled) => localDataSource.setDevMode(enabled);

  @override
  Future<bool> getNotificationsEnabled() =>
      localDataSource.getNotificationsEnabled();

  @override
  Future<void> setNotificationsEnabled(bool enabled) =>
      localDataSource.setNotificationsEnabled(enabled);

  @override
  Future<bool> getAutoSyncEnabled() => localDataSource.getAutoSyncEnabled();

  @override
  Future<void> setAutoSyncEnabled(bool enabled) =>
      localDataSource.setAutoSyncEnabled(enabled);

  @override
  Future<bool> getSyncMobileData() => localDataSource.getSyncMobileData();

  @override
  Future<void> setSyncMobileData(bool enabled) =>
      localDataSource.setSyncMobileData(enabled);

  @override
  Future<List<ActivityNotificationModel>> getActivityFeed() =>
      localDataSource.getActivityFeed();

  @override
  Future<void> addActivityNotification(
    ActivityNotificationModel notification,
  ) => localDataSource.addActivityNotification(notification);

  @override
  Future<void> clearActivityFeed() => localDataSource.clearActivityFeed();
}
