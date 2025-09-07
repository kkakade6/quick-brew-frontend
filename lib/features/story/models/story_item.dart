class StoryItem {
  final String id;
  final String title;
  final String source;
  final String? imageUrl;
  final String publishedAt; // ISO
  final List<String> bullets;
  final String whyItMatters;
  final String url;
  final int likeCount;
  final bool liked;

  StoryItem({
    required this.id,
    required this.title,
    required this.source,
    required this.imageUrl,
    required this.publishedAt,
    required this.bullets,
    required this.whyItMatters,
    required this.url,
    required this.likeCount,
    required this.liked,
  });

  factory StoryItem.fromJson(Map<String, dynamic> j) => StoryItem(
    id: j['id'] as String,
    title: j['title'] ?? '',
    source: j['source'] ?? '',
    imageUrl: j['image_url'],
    publishedAt: j['published_at'] ?? '',
    bullets: (j['bullets'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
    whyItMatters: j['why_it_matters'] ?? '',
    url: j['url'] ?? '',
    likeCount: j['like_count'] as int? ?? 0,
    liked: j['liked'] as bool? ?? false,
  );
}
