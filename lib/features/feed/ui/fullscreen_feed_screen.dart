import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config.dart';
import 'category_pager.dart';

class FullscreenFeedScreen extends ConsumerStatefulWidget {
  const FullscreenFeedScreen({super.key});

  @override
  ConsumerState<FullscreenFeedScreen> createState() => _FullscreenFeedScreenState();
}

class _FullscreenFeedScreenState extends ConsumerState<FullscreenFeedScreen>
    with TickerProviderStateMixin {
  late final TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: AppConfig.categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quick Brew'),
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: AppConfig.categories.map((c) => Tab(text: c.toUpperCase())).toList(),
        ),

      ),

      // 👇 Add Drawer here
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // 👇 Custom compact header
            Container(
              padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
              child: Row(
                children: [
                  // Logo
                  Image.asset(
                    'assets/logo.png',
                    height: 32,
                    width: 32,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 12),
                  // App name + tagline
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "QuickBrew",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Your Daily Sip of News",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const Divider(),

            // 👇 Section title
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                "Navigation",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("Home"),
              onTap: () {
                context.go('/');
              },
            ),
            ListTile(
              leading: const Icon(Icons.today),
              title: const Text("Daily Digest"),
              onTap: () {
                context.push('/digest');
              },
            ),
            ListTile(
              leading: const Icon(Icons.bookmark),
              title: const Text("Saved Articles"),
              onTap: () {
                context.push('/bookmarks');
              },
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.star),
              title: const Text("Subscription"),
              onTap: () {
                context.push('/subscription');
              },
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text("About"),
              onTap: () {
                context.push('/about');
              },
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text("Account"),
              onTap: () {
                context.push('/account');
              },
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip),
              title: const Text("Privacy"),
              onTap: () {
                context.push('/privacy');
              },
            ),
          ],
        ),
      ),

      body: TabBarView(
        controller: _tabs,
        children:
        AppConfig.categories.map((slug) => CategoryPager(slug: slug)).toList(),
      ),
    );
  }
}
