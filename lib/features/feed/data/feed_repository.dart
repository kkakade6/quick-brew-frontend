import 'package:dio/dio.dart';
import '../../../core/api.dart';
import '../models/feed_item.dart';

class FeedRepository {
  final Dio _dio = buildDio();

  /// Returns (items, nextCursor)
  Future<(List<FeedItem>, int?)> fetch({
    required String category,
    int? cursor,
    int limit = 20,
  }) async {
    final resp = await _dio.get('/feed', queryParameters: {
      'category': category,
      if (cursor != null) 'cursor': cursor,
      'limit': limit,
    });
    final data = resp.data as Map<String, dynamic>;
    final itemsJson = (data['items'] as List<dynamic>? ?? []);
    final items = itemsJson.map((e) => FeedItem.fromJson(e as Map<String, dynamic>)).toList();
    final next = data['next_cursor'] as int?;
    return (items, next);
  }
}
