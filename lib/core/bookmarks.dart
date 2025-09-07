import 'package:hive_flutter/hive_flutter.dart';

class BookmarkService {
  static const boxName = 'bookmarks';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(boxName);
  }

  static Future<void> add(String storyId) async {
    final box = Hive.box<String>(boxName);
    await box.put(storyId, storyId);
  }

  static Future<void> remove(String storyId) async {
    final box = Hive.box<String>(boxName);
    await box.delete(storyId);
  }

  static bool isBookmarked(String storyId) {
    final box = Hive.box<String>(boxName);
    return box.containsKey(storyId);
  }

  static List<String> getAll() {
    final box = Hive.box<String>(boxName);
    return box.values.toList();
  }
}
