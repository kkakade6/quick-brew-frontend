class FeedItem {
  final String id;
  final String title;
  final String source;
  final String? imageUrl;
  final String publishedAt; // ISO string
  final List<String> bullets; // length 5
  final String whyItMatters;
  final String url;

  FeedItem({
    required this.id,
    required this.title,
    required this.source,
    required this.imageUrl,
    required this.publishedAt,
    required this.bullets,
    required this.whyItMatters,
    required this.url,
  });

  factory FeedItem.fromJson(Map<String, dynamic> j) => FeedItem(
    id: j['id'] as String,
    title: j['title'] as String? ?? '',
    source: j['source'] as String? ?? '',
    imageUrl: j['image_url'] as String?,
    publishedAt: j['published_at'] as String? ?? '',
    bullets: (j['bullets'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
    whyItMatters: j['why_it_matters'] as String? ?? '',
    url: j['url'] as String? ?? '',
  );
}
