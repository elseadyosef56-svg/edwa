import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:muslim_libya/features/home/screens/home_screen.dart';
import 'package:muslim_libya/features/quran/screens/quran_screen.dart';
import 'package:muslim_libya/features/quran/screens/quran_reader_screen.dart';
import 'package:muslim_libya/features/tafsir/screens/tafsir_screen.dart';
import 'package:muslim_libya/features/tasbih/screens/tasbih_screen.dart';
import 'package:muslim_libya/features/duaa/screens/duaa_screen.dart';
import 'package:muslim_libya/features/khatma/screens/khatma_screen.dart';
import 'package:muslim_libya/features/settings/screens/settings_screen.dart';
import 'package:muslim_libya/widgets/main_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    debugLogDiagnostics: false,
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            name: 'home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/quran',
            name: 'quran',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: QuranScreen(),
            ),
          ),
          GoRoute(
            path: '/tasbih',
            name: 'tasbih',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: TasbihScreen(),
            ),
          ),
          GoRoute(
            path: '/duaa',
            name: 'duaa',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DuaaScreen(),
            ),
          ),
          GoRoute(
            path: '/settings',
            name: 'settings',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/quran/reader',
        name: 'quran-reader',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return CustomTransitionPage(
            child: QuranReaderScreen(
              surahNumber: extra['surahNumber'] ?? 1,
              initialPage: extra['initialPage'] ?? 1,
            ),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                )),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: '/tafsir',
        name: 'tafsir',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return CustomTransitionPage(
            child: TafsirScreen(
              surahNumber: extra['surahNumber'] ?? 1,
              ayahNumber: extra['ayahNumber'] ?? 1,
            ),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          );
        },
      ),
      GoRoute(
        path: '/khatma',
        name: 'khatma',
        parentNavigatorKey: _rootNavigatorKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const KhatmaScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1, 0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: child,
            );
          },
        ),
      ),
    ],
  );
});
