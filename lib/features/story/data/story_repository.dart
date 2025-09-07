import 'package:dio/dio.dart';
import '../../../core/api.dart';
import '../models/story_item.dart';

class StoryRepository {
  final Dio _dio = buildDio();

  Future<StoryItem> fetchById(String id) async {
    final resp = await _dio.get('/story/$id');
    return StoryItem.fromJson(resp.data);
  }

  Future<(int, bool)> toggleLike(String id) async {
    final resp = await _dio.post('/story/$id/like');
    final data = resp.data as Map<String, dynamic>;
    return (data['like_count'] as int? ?? 0, data['liked'] as bool? ?? false);
  }
}
