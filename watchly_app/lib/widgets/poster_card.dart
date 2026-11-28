import 'package:flutter/material.dart';
import '../config.dart';
import '../models/media_item.dart';
import '../screens/details_screen.dart';

class PosterCard extends StatelessWidget {
  final MediaItem item;
  final double? width;
  const PosterCard({super.key, required this.item, this.width});

  @override
  Widget build(BuildContext context) {
    final url = imageUrl(item.posterPath);
    final placeholder = Container(
      color: Colors.black26,
      child: const Center(child: Icon(Icons.movie, size: 40)),
    );

    final card = InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => DetailsScreen(type: item.type, id: item.id)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox.expand(
                child: url == null
                    ? placeholder
                    : Image.network(url,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => placeholder),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          Row(
            children: [
              const Icon(Icons.star, size: 14, color: Colors.amber),
              const SizedBox(width: 2),
              Text(item.rating.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 12)),
              if (item.year.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(item.year,
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ],
          ),
        ],
      ),
    );

    return width == null ? card : SizedBox(width: width, child: card);
  }
}