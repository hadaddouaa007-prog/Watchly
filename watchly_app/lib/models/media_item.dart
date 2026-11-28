class MediaItem {
  final int id;
  final String type; // "movie" ou "tv"
  final String title;
  final String? posterPath;
  final double rating;
  final String year;

  MediaItem({
    required this.id,
    required this.type,
    required this.title,
    required this.posterPath,
    required this.rating,
    required this.year,
  });

  factory MediaItem.fromJson(Map<String, dynamic> j, {String? type}) {
    final date = (j['release_date'] ?? j['first_air_date'] ?? '') as String;
    return MediaItem(
      id: (j['id'] as num).toInt(),
      type: type ?? (j['media_type'] as String? ?? 'movie'),
      title: (j['title'] ?? j['name'] ?? 'Sans titre') as String,
      posterPath: j['poster_path'] as String?,
      rating: (j['vote_average'] as num?)?.toDouble() ?? 0,
      year: date.length >= 4 ? date.substring(0, 4) : '',
    );
  }
}