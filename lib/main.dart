import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/feed/ui/fullscreen_feed_screen.dart';
import 'features/bookmarks/ui/bookmarks_screen.dart';
import 'core/bookmarks.dart';
import 'features/story/ui/story_screen.dart';
import 'features/misc/ui/stub_pages.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'features/auth/ui/account_screen.dart';




void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://ckesooschzewecftuhaj.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNrZXNvb3NjaHpld2VjZnR1aGFqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTYzODY2MTAsImV4cCI6MjA3MTk2MjYxMH0.ekulTVqhi-84v4e2IlEK9RfgmLDKjZYUFDKvgnoinYs',
  );


  await BookmarkService.init(); // init Hive for bookmarks
  runApp(const ProviderScope(child: QuickBrewApp()));
}

class QuickBrewApp extends StatelessWidget {
  const QuickBrewApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      useMaterial3: true,
    );

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const FullscreenFeedScreen(),
        ),
        GoRoute(
          path: '/bookmarks',
          builder: (context, state) => const BookmarksScreen(),
        ),
        GoRoute(
          path: '/digest',
          builder: (context, state) => const DigestScreen(),
        ),
        GoRoute(
          path: '/subscription',
          builder: (context, state) => const SubscriptionScreen(),
        ),
        GoRoute(
          path: '/about',
          builder: (context, state) => const AboutScreen(),
        ),
        GoRoute(
          path: '/privacy',
          builder: (context, state) => const PrivacyScreen(),
        ),
        GoRoute(
          path: '/account',
          builder: (context, state) => const AccountScreen(),
        ),
        GoRoute(
          path: '/story/:id',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return StoryScreen(storyId: id);
          },
        ),
      ],

    );

    return MaterialApp.router(
      title: 'Quick Brew',
      theme: theme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
