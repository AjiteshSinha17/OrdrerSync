import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_app/core/config/app_router.dart';
import 'package:test_app/core/config/injection_container.dart';
import 'package:test_app/core/services/theme_service.dart';
import 'package:test_app/core/theme/app_theme.dart';
import 'package:test_app/features/profile/presentation/bloc/developer_bloc.dart';
import 'package:test_app/features/profile/presentation/bloc/notification_bloc.dart';
import 'package:test_app/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:test_app/features/profile/presentation/bloc/settings_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize dependency injection and local services (Hive, API, etc.)
  await initDI();

  runApp(const OrderSyncApp());
}

class OrderSyncApp extends StatelessWidget {
  const OrderSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = sl<ThemeService>();

    return MultiBlocProvider(
      providers: [
        BlocProvider<SettingsBloc>(
          create: (context) =>
              sl<SettingsBloc>()..add(const LoadSettingsEvent()),
        ),
        BlocProvider<ProfileBloc>(
          create: (context) => sl<ProfileBloc>()..add(const LoadProfileEvent()),
        ),
        BlocProvider<DeveloperBloc>(create: (context) => sl<DeveloperBloc>()),
        BlocProvider<NotificationBloc>(
          create: (context) =>
              sl<NotificationBloc>()..add(const LoadNotificationsEvent()),
        ),
      ],
      child: ListenableBuilder(
        listenable: themeService,
        builder: (context, _) {
          return MaterialApp.router(
            title: 'OrderSync',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeService.themeMode,
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
