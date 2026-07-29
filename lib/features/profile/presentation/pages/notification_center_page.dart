import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/core/utils/extensions.dart';
import 'package:test_app/core/widgets/empty_state.dart';
import 'package:test_app/features/profile/presentation/bloc/notification_bloc.dart';
import 'package:test_app/features/profile/presentation/widgets/notification_card.dart';
import 'package:test_app/features/profile/presentation/widgets/section_header.dart';

/// Notification Center & Activity Feed Page.
class NotificationCenterPage extends StatelessWidget {
  const NotificationCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Activity Notification Center'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Clear Feed',
            onPressed: () {
              context.read<NotificationBloc>().add(
                const ClearNotificationsEvent(),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<NotificationBloc, NotificationState>(
        builder: (context, state) {
          if (state is NotificationLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is NotificationLoaded) {
            if (state.notifications.isEmpty) {
              return EmptyState.noNotifications();
            }
            return ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: state.notifications.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return SectionHeader(
                    title: 'System Activity Log (Newest First)',
                    isDark: isDark,
                  );
                }
                final notification = state.notifications[index - 1];
                return NotificationCard(
                  notification: notification,
                  isDark: isDark,
                );
              },
            );
          }
          return EmptyState.noNotifications();
        },
      ),
    );
  }
}
