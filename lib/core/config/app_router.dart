import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:test_app/core/constants/route_constants.dart';
import 'package:test_app/core/widgets/main_shell.dart';
import 'package:test_app/features/orders/presentation/pages/analytics_page.dart';
import 'package:test_app/features/orders/presentation/pages/dashboard_page.dart';
import 'package:test_app/features/orders/presentation/pages/order_details_page.dart';
import 'package:test_app/features/orders/presentation/pages/splash_page.dart';
import 'package:test_app/features/orders/presentation/pages/update_status_page.dart';
import 'package:test_app/features/profile/data/models/employee_profile_model.dart';
import 'package:test_app/features/profile/presentation/pages/about_page.dart';
import 'package:test_app/features/profile/presentation/pages/app_settings_page.dart';
import 'package:test_app/features/profile/presentation/pages/developer_tools_page.dart';
import 'package:test_app/features/profile/presentation/pages/employee_profile_details_page.dart';
import 'package:test_app/features/profile/presentation/pages/notification_center_page.dart';
import 'package:test_app/features/profile/presentation/pages/profile_page.dart';
import 'package:test_app/features/profile/presentation/pages/sync_center_page.dart';
import 'package:test_app/features/sync/conflict/presentation/pages/conflict_history_page.dart';
import 'package:test_app/features/sync/presentation/pages/queue_page.dart';

/// App Router configuration using GoRouter with StatefulShellRoute
/// for a persistent bottom navigation bar across all primary screens.
class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: RouteConstants.splashPath,
    routes: [
      // ── Splash (no shell / nav bar) ────────────────────────────────
      GoRoute(
        path: RouteConstants.splashPath,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SplashPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
        ),
      ),

      // ── Main Shell — persistent nav bar wraps all tab branches ──────
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainShell(
          navigationShell: navigationShell,
        ),
        branches: [
          // ── Branch 0: Orders (Dashboard + Order sub-routes) ─────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteConstants.dashboardPath,
                pageBuilder: (context, state) => CustomTransitionPage(
                  key: state.pageKey,
                  child: const DashboardPage(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity:
                          CurveTween(curve: Curves.easeInOut).animate(animation),
                      child: child,
                    );
                  },
                  transitionDuration: const Duration(milliseconds: 250),
                ),
                routes: [
                  // Order Details — nested inside Orders branch
                  GoRoute(
                    path: 'order/:id',
                    pageBuilder: (context, state) {
                      final id = state.pathParameters['id'] ?? '';
                      return CustomTransitionPage(
                        key: state.pageKey,
                        child: OrderDetailsPage(orderId: id),
                        transitionsBuilder:
                            (context, animation, secondaryAnimation, child) {
                          return SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(1, 0),
                              end: Offset.zero,
                            ).animate(CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeInOut,
                            )),
                            child: child,
                          );
                        },
                        transitionDuration: const Duration(milliseconds: 250),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'update',
                        pageBuilder: (context, state) {
                          final id = state.pathParameters['id'] ?? '';
                          return CustomTransitionPage(
                            key: state.pageKey,
                            child: UpdateStatusPage(orderId: id),
                            transitionsBuilder: (context, animation,
                                secondaryAnimation, child) {
                              return SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 1),
                                  end: Offset.zero,
                                ).animate(CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeInOut,
                                )),
                                child: child,
                              );
                            },
                            transitionDuration: const Duration(milliseconds: 250),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // ── Branch 1: History (Conflict History) ────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteConstants.conflictPath,
                pageBuilder: (context, state) => CustomTransitionPage(
                  key: state.pageKey,
                  child: const ConflictHistoryPage(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity:
                          CurveTween(curve: Curves.easeInOut).animate(animation),
                      child: child,
                    );
                  },
                  transitionDuration: const Duration(milliseconds: 250),
                ),
              ),
            ],
          ),

          // ── Branch 2: Sync (Queue + Analytics) ──────────────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteConstants.queuePath,
                pageBuilder: (context, state) => CustomTransitionPage(
                  key: state.pageKey,
                  child: const QueuePage(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity:
                          CurveTween(curve: Curves.easeInOut).animate(animation),
                      child: child,
                    );
                  },
                  transitionDuration: const Duration(milliseconds: 250),
                ),
                routes: [
                  GoRoute(
                    path: 'analytics',
                    pageBuilder: (context, state) => CustomTransitionPage(
                      key: state.pageKey,
                      child: const AnalyticsPage(),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeInOut,
                          )),
                          child: child,
                        );
                      },
                      transitionDuration: const Duration(milliseconds: 250),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // ── Branch 3: Settings (Profile Hub + sub-pages) ────────────
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteConstants.profilePath,
                pageBuilder: (context, state) => CustomTransitionPage(
                  key: state.pageKey,
                  child: const ProfilePage(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity:
                          CurveTween(curve: Curves.easeInOut).animate(animation),
                      child: child,
                    );
                  },
                  transitionDuration: const Duration(milliseconds: 250),
                ),
                routes: [
                  GoRoute(
                    path: 'details',
                    pageBuilder: (context, state) => CustomTransitionPage(
                      key: state.pageKey,
                      child: const EmployeeProfileDetailsPage(
                        profile: EmployeeProfileModel.defaultProfile,
                      ),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeInOut,
                          )),
                          child: child,
                        );
                      },
                      transitionDuration: const Duration(milliseconds: 250),
                    ),
                  ),
                  GoRoute(
                    path: 'settings',
                    pageBuilder: (context, state) => CustomTransitionPage(
                      key: state.pageKey,
                      child: const AppSettingsPage(),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeInOut,
                          )),
                          child: child,
                        );
                      },
                      transitionDuration: const Duration(milliseconds: 250),
                    ),
                  ),
                  GoRoute(
                    path: 'sync',
                    pageBuilder: (context, state) => CustomTransitionPage(
                      key: state.pageKey,
                      child: const SyncCenterPage(),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeInOut,
                          )),
                          child: child,
                        );
                      },
                      transitionDuration: const Duration(milliseconds: 250),
                    ),
                  ),
                  GoRoute(
                    path: 'developer',
                    pageBuilder: (context, state) => CustomTransitionPage(
                      key: state.pageKey,
                      child: const DeveloperToolsPage(),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeInOut,
                          )),
                          child: child,
                        );
                      },
                      transitionDuration: const Duration(milliseconds: 250),
                    ),
                  ),
                  GoRoute(
                    path: 'notifications',
                    pageBuilder: (context, state) => CustomTransitionPage(
                      key: state.pageKey,
                      child: const NotificationCenterPage(),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeInOut,
                          )),
                          child: child,
                        );
                      },
                      transitionDuration: const Duration(milliseconds: 250),
                    ),
                  ),
                  GoRoute(
                    path: 'about',
                    pageBuilder: (context, state) => CustomTransitionPage(
                      key: state.pageKey,
                      child: const AboutPage(),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                        return SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(1, 0),
                            end: Offset.zero,
                          ).animate(CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeInOut,
                          )),
                          child: child,
                        );
                      },
                      transitionDuration: const Duration(milliseconds: 250),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
