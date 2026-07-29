import 'package:equatable/equatable.dart';

/// Types of activity notifications.
enum NotificationType { sync, queue, conflict, settings, system }

/// Activity Notification Model for Notification Center activity feed.
class ActivityNotificationModel extends Equatable {
  const ActivityNotificationModel({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.type,
  });

  factory ActivityNotificationModel.fromJson(Map<String, dynamic> json) {
    return ActivityNotificationModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      type: NotificationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotificationType.system,
      ),
    );
  }
  final String id;
  final String title;
  final String description;
  final DateTime timestamp;
  final NotificationType type;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
      'type': type.name,
    };
  }

  /// Initial sample activity feed items.
  static List<ActivityNotificationModel> get sampleFeed => [
    ActivityNotificationModel(
      id: '1',
      title: 'Manual Sync Completed',
      description:
          'All 14 pending queue items successfully synchronized to backend server.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
      type: NotificationType.sync,
    ),
    ActivityNotificationModel(
      id: '2',
      title: 'Order ORD-1024 Synced',
      description:
          'Order status updated to Delivered with digital proof payload.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 24)),
      type: NotificationType.queue,
    ),
    ActivityNotificationModel(
      id: '3',
      title: 'Offline Engine Active',
      description:
          'Network disconnected. Local storage queuing enabled automatically.',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      type: NotificationType.system,
    ),
    ActivityNotificationModel(
      id: '4',
      title: 'Theme Preference Saved',
      description:
          'Application theme updated and persisted to Hive local storage.',
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      type: NotificationType.settings,
    ),
    ActivityNotificationModel(
      id: '5',
      title: 'Zero Conflict Audit',
      description:
          'Conflict detection engine validated server state with zero collisions.',
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      type: NotificationType.conflict,
    ),
  ];

  @override
  List<Object?> get props => [id, title, description, timestamp, type];
}
