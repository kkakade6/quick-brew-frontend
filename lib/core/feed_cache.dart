import 'package:hive_flutter/hive_flutter.dart';

class FeedCache {
  static Future<void> saveFeed(String category, Map<String, dynamic> data) async {
    final box = await Hive.openBox<Map>('feed_cache');
    await box.put(category, data);
  }

  static Future<Map<String, dynamic>?> getFeed(String category) async {
    final box = await Hive.openBox<Map>('feed_cache');
    return box.get(category) as Map<String, dynamic>?;
  }
}
