import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../core/api.dart';
import '../../core/feed_cache.dart';
import '../story/models/story_item.dart';

// --- Feed State ---
class FeedState {
  final List<StoryItem> items;
  FeedState({required this.items});

  factory FeedState.fromJson(Map<String, dynamic> json) {
    final list = (json['items'] as List<dynamic>? ?? [])
        .map((e) => StoryItem.fromJson(e as Map<String, dynamic>))
        .toList();
    return FeedState(items: list);
  }
}

// --- API Provider ---
final apiProvider = Provider<Dio>((ref) => buildDio());

// --- Feed Controller ---
final feedControllerProvider =
StateNotifierProvider<FeedController, AsyncValue<FeedState>>(
      (ref) => FeedController(ref),
);

class FeedController extends StateNotifier<AsyncValue<FeedState>> {
  final Ref ref;
  FeedController(this.ref) : super(const AsyncLoading());

  Future<void> loadInitial(String category) async {
    state = const AsyncLoading();
    try {
      final dio = ref.read(apiProvider);
      final resp = await dio.get('/feed?category=$category');
      final data = resp.data as Map<String, dynamic>;

      // Save response to cache
      await FeedCache.saveFeed(category, data);

      state = AsyncData(FeedState.fromJson(data));
    } catch (e) {
      print("⚠️ API failed, loading from cache: $e");
      final cached = await FeedCache.getFeed(category);
      if (cached != null) {
        print("✅ Loaded from cache for $category");
        state = AsyncData(FeedState.fromJson(cached));
      } else {
        state = AsyncError(e, StackTrace.current);
      }
    }
  }
}
