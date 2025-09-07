import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config.dart';
import 'package:quick_brew/features/feed/providers.dart';
import 'news_card.dart';
import '../../../core/date_format.dart';
import 'package:go_router/go_router.dart';



class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> with TickerProviderStateMixin {
  late final TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: AppConfig.categories.length, vsync: this);
    // default category is 'tech'; sync tab to it
    _tab.index = AppConfig.categories.indexOf(ref.read(selectedCategoryProvider));
    _tab.addListener(() {
      final slug = AppConfig.categories[_tab.index];
      ref.read(selectedCategoryProvider.notifier).state = slug;
      ref.read(feedControllerProvider.notifier).loadInitial(slug);
    });
    // initial load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final slug = ref.read(selectedCategoryProvider);
      ref.read(feedControllerProvider.notifier).loadInitial(slug);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedControllerProvider);
    final slug = ref.watch(selectedCategoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quick Brew'),
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          tabs: AppConfig.categories.map((c) => Tab(text: c.toUpperCase())).toList(),
        ),
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: TextButton(
            onPressed: () => ref.read(feedControllerProvider.notifier).loadInitial(slug),
            child: Text('Error: $e — Tap to retry'),
          ),
        ),
        data: (data) {
          final items = data.items;
          return RefreshIndicator(
            onRefresh: () => ref.read(feedControllerProvider.notifier).loadInitial(slug),
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: items.length + 1, // +1 for "Load more" button
              itemBuilder: (context, index) {
                // inside itemBuilder:
                if (index < items.length) {
                  final it = items[index];
                  return InkWell(
                    onTap: () => context.push('/story/${it.id}'),
                    child: NewsCard(item: it),
                  );
                }
                // Load more button
                if (data.nextCursor == null) {
                  return const SizedBox(height: 80); // no more
                }
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: ElevatedButton(
                      onPressed: data.loadingMore
                          ? null
                          : () => ref.read(feedControllerProvider.notifier).loadMore(slug),
                      child: data.loadingMore
                          ? const SizedBox(
                          height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Load more'),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
