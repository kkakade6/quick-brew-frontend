import 'package:flutter/material.dart';
import '../../../core/date_format.dart';
import '../models/feed_item.dart';

class NewsCard extends StatelessWidget {
  final FeedItem item;
  const NewsCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final ts = formatPublishedAt(item.publishedAt);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              item.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),

            // Meta row: source + date/time
            Row(
              children: [
                Text(item.source, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(width: 8),
                const Text('•'),
                const SizedBox(width: 8),
                Text(ts, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 12),

            // Bullets (5)
            ...item.bullets.map((b) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• '),
                  Expanded(child: Text(b)),
                ],
              ),
            )),

            const SizedBox(height: 10),

            // Why it matters (highlight)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(10),
              child: Text(
                item.whyItMatters,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
