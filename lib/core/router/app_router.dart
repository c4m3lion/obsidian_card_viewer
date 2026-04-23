import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/notes/screens/home_screen.dart';
import '../../features/notes/screens/note_detail_screen.dart';
import '../../features/notes/screens/note_edit_screen.dart';
import '../../features/onboarding/screens/vault_picker_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../providers/settings_provider.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final settingsAsync = ref.watch(settingsProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      // While settings are loading, stay put
      if (settingsAsync.isLoading || settingsAsync.hasError) return null;

      final vaultPath = settingsAsync.requireValue.vaultPath;
      final onOnboarding = state.matchedLocation == '/onboarding';

      if (vaultPath == null || vaultPath.isEmpty) {
        return onOnboarding ? null : '/onboarding';
      }
      if (onOnboarding) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const VaultPickerScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'note/:encodedPath',
            builder: (context, state) {
              final encodedPath = state.pathParameters['encodedPath']!;
              return NoteDetailScreen(encodedPath: encodedPath);
            },
            routes: [
              GoRoute(
                path: 'edit',
                builder: (context, state) {
                  final encodedPath = state.pathParameters['encodedPath']!;
                  return NoteEditScreen(encodedPath: encodedPath);
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text('Page not found: ${state.error}'))),
  );
});
