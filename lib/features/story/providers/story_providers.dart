import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/story_repository.dart';
import '../models/story_item.dart';

final storyRepoProvider = Provider((ref) => StoryRepository());

class StoryLikeState {
  final int likeCount;
  final bool liked;
  const StoryLikeState({required this.likeCount, required this.liked});
}

final storyLikesProvider =
StateNotifierProvider.family<StoryLikesNotifier, StoryLikeState, String>(
      (ref, storyId) => StoryLikesNotifier(ref, storyId),
);

class StoryLikesNotifier extends StateNotifier<StoryLikeState> {
  final Ref _ref;
  final String storyId;

  StoryLikesNotifier(this._ref, this.storyId)
      : super(const StoryLikeState(likeCount: 0, liked: false)) {
    _init();
  }

  Future<void> _init() async {
    try {
      final repo = _ref.read(storyRepoProvider);
      final item = await repo.fetchById(storyId);
      state = StoryLikeState(likeCount: item.likeCount, liked: item.liked);
    } catch (_) {}
  }

  Future<void> toggle() async {
    final repo = _ref.read(storyRepoProvider);
    final (count, liked) = await repo.toggleLike(storyId);
    state = StoryLikeState(likeCount: count, liked: liked);
  }
}
