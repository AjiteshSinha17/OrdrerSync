import 'package:equatable/equatable.dart';

class SettingsModel extends Equatable {
  const SettingsModel({required this.themeMode, this.lastSyncTime});

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      themeMode: json['themeMode'] as String? ?? 'system',
      lastSyncTime: json['lastSyncTime'] as String?,
    );
  }
  final String themeMode;
  final String? lastSyncTime;

  Map<String, dynamic> toJson() {
    return {'themeMode': themeMode, 'lastSyncTime': lastSyncTime};
  }

  @override
  List<Object?> get props => [themeMode, lastSyncTime];
}
