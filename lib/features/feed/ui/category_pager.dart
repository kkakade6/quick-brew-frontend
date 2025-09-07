import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/date_format.dart';
import '../../story/providers/story_providers.dart';
import '../../story/models/story_item.dart';
import '../../../core/config.dart';
import '../providers.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/bookmarks.dart';


class CategoryPager extends ConsumerStatefulWidget {
  final String slug;
  const CategoryPager({super.key, required this.slug});

  @override
  ConsumerState<CategoryPager> createState() => _CategoryPagerState();
}

class _CategoryPagerState extends ConsumerState<CategoryPager> {
  final _page = PageController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(feedControllerProvider.notifier).loadInitial(widget.slug);
    });
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    )) {
      print("Could not open $url");
    }
  }


  @override
  Widget build(BuildContext context) {
    final state = ref.watch(feedControllerProvider);
    final slug = widget.slug;

    return state.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: TextButton(
          onPressed: () => ref.read(feedControllerProvider.notifier).loadInitial(slug),
          child: Text('Error: $e — retry'),
        ),
      ),
      data: (data) {
        final items = data.items;
        if (items.isEmpty) {
          return const Center(child: Text('No stories'));
        }

        return PageView.builder(
          controller: _page,
          scrollDirection: Axis.vertical,
          itemCount: items.length,
          itemBuilder: (context, index) {
            final it = items[index];
            final ts = formatPublishedAt(it.publishedAt);

            return GestureDetector(
              onDoubleTap: () =>
                  ref.read(storyLikesProvider(it.id).notifier).toggle(),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Text(it.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold)),

                          const SizedBox(height: 8),

                          // Source + time
                          Row(
                            children: [
                              Text(it.source, style: Theme.of(context).textTheme.bodySmall),
                              const SizedBox(width: 8),
                              const Text('•'),
                              const SizedBox(width: 8),
                              Text(ts, style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Optional smaller image
                          if (it.imageUrl != null && it.imageUrl!.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: AspectRatio(
                                aspectRatio: 16 / 7, // smaller than 16/9
                                child: Image.network(it.imageUrl!, fit: BoxFit.cover),
                              ),
                            ),

                          const SizedBox(height: 10),
                          // Bullets
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ...it.bullets.map((b) => Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('• '),
                                        Expanded(child: Text(b, maxLines: 2, overflow: TextOverflow.ellipsis)),
                                      ],
                                    ),
                                  )),
                                  const SizedBox(height: 10),
                                  Text('Why it matters',
                                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      )),
                                  const SizedBox(height: 6),
                                  Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary
                                          .withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.all(10),
                                    child: Text(it.whyItMatters),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ),
                            ),
                          ),

                          // Bottom row
                          Row(
                            children: [
                              TextButton(
                                onPressed: () => _openUrl(it.url),
                                child: const Text('Source link'),
                              ),
                              const Spacer(),
                              // 👇 BOOKMARK button
                              StatefulBuilder(
                                builder: (context, setStateSB) {
                                  final isSaved = BookmarkService.isBookmarked(it.id);
                                  return IconButton(
                                    icon: Icon(
                                      isSaved ? Icons.bookmark : Icons.bookmark_border,
                                      color: isSaved ? Colors.amber : null,
                                    ),
                                    onPressed: () async {
                                      if (isSaved) {
                                        await BookmarkService.remove(it.id);
                                      } else {
                                        await BookmarkService.add(it.id);
                                      }
                                      setStateSB(() {}); // refresh only this widget
                                    },
                                  );
                                },
                              ),

                              Consumer(
                                builder: (context, ref, _) {
                                  final likeState = ref.watch(storyLikesProvider(it.id));
                                  return Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          likeState.liked
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: likeState.liked
                                              ? Colors.red
                                              : null,
                                        ),
                                        onPressed: () => ref
                                            .read(storyLikesProvider(it.id).notifier)
                                            .toggle(),
                                      ),
                                      Text('${likeState.likeCount}'),
                                    ],
                                  );
                                },
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
