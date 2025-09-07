import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/date_format.dart';
import '../../../core/bookmarks.dart'; // 👈 added
import '../data/story_repository.dart';
import '../models/story_item.dart';
import '../providers/story_providers.dart';

final _repoProvider = Provider((ref) => StoryRepository());
final storyFutureProvider = FutureProvider.family<StoryItem, String>((ref, id) {
  return ref.read(_repoProvider).fetchById(id);
});

class StoryScreen extends ConsumerWidget {
  final String storyId;
  const StoryScreen({super.key, required this.storyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storyAsync = ref.watch(storyLikesProvider(storyId)); // 👈 like state
    final data = ref.watch(storyFutureProvider(storyId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quick Brew'),
        actions: [
          // 👇 Bookmark toggle
          Consumer(
            builder: (context, ref, _) {
              final isSaved = BookmarkService.isBookmarked(storyId);
              return IconButton(
                icon: Icon(
                  isSaved ? Icons.bookmark : Icons.bookmark_border,
                  color: isSaved ? Colors.amber : null,
                ),
                onPressed: () async {
                  if (isSaved) {
                    await BookmarkService.remove(storyId);
                  } else {
                    await BookmarkService.add(storyId);
                  }
                  // rebuild AppBar to refresh icon
                  (context as Element).markNeedsBuild();
                },
              );
            },
          ),
        ],
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: TextButton(
            onPressed: () => ref.refresh(storyFutureProvider(storyId)),
            child: Text('Error: $e — Tap to retry'),
          ),
        ),
        data: (item) {
          final ts = formatPublishedAt(item.publishedAt);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  item.title,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),

                // Source + date/time
                Row(
                  children: [
                    Text(item.source,
                        style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(width: 8),
                    const Text('•'),
                    const SizedBox(width: 8),
                    Text(ts, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),

                const SizedBox(height: 16),

                // Optional image
                if (item.imageUrl != null && item.imageUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(item.imageUrl!, fit: BoxFit.cover),
                  ),

                const SizedBox(height: 16),

                // Bullets (5)
                ...item.bullets.map(
                      (b) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• '),
                        Expanded(child: Text(b)),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Why it matters
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    item.whyItMatters,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),

                const SizedBox(height: 20),

                // Like button + counter
                Consumer(
                  builder: (context, ref, _) {
                    final likeState = ref.watch(storyLikesProvider(item.id));
                    return Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            likeState.liked
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: likeState.liked ? Colors.red : null,
                          ),
                          onPressed: () => ref
                              .read(storyLikesProvider(item.id).notifier)
                              .toggle(),
                        ),
                        Text('${likeState.likeCount} likes'),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Read Original (source link)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final uri = Uri.parse(item.url);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri,
                            mode: LaunchMode.externalApplication);
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Cannot open link')),
                        );
                      }
                    },
                    child: const Text('Read Original'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
