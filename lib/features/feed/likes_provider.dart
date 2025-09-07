import 'package:flutter_riverpod/flutter_riverpod.dart';

class LikesNotifier extends StateNotifier<Set<String>> {
  LikesNotifier() : super(<String>{});

  bool isLiked(String id) => state.contains(id);

  void toggle(String id) {
    final next = Set<String>.from(state);
    next.contains(id) ? next.remove(id) : next.add(id);
    state = next;
  }
}

final likesProvider =
StateNotifierProvider<LikesNotifier, Set<String>>((ref) => LikesNotifier());
