import 'package:flutter/material.dart';
import '../../../core/bookmarks.dart';
import '../../story/data/story_repository.dart';
import '../../story/models/story_item.dart';
import 'package:go_router/go_router.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  List<StoryItem> _stories = [];
  final repo = StoryRepository();

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    final ids = BookmarkService.getAll();
    final List<StoryItem> items = [];
    for (final id in ids) {
      try {
        final item = await repo.fetchById(id);
        items.add(item);
      } catch (e) {
        print("Failed to load bookmarked story $id: $e");
      }
    }
    setState(() {
      _stories = items;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_stories.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("No bookmarks yet")),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Bookmarks")),
      body: ListView.builder(
        itemCount: _stories.length,
        itemBuilder: (context, i) {
          final it = _stories[i];
          return ListTile(
            title: Text(it.title),
            subtitle: Text(it.source),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {
              context.push('/story/${it.id}');
            },
          );
        },
      ),
    );
  }
}
