const statusLabels = {
  'avoir': 'À voir',
  'encours': 'En cours',
  'vu': 'Vu',
};

class LibraryItem {
  final String id;
  final int tmdbId;
  final String mediaType;
  final String title;
  final String? posterPath;
  final String status;
  final int? rating;
  final String? review;

  LibraryItem({
    required this.id,
    required this.tmdbId,
    required this.mediaType,
    required this.title,
    required this.posterPath,
    required this.status,
    required this.rating,
    required this.review,
  });

  factory LibraryItem.fromJson(Map<String, dynamic> j) => LibraryItem(
        id: j['id'] as String,
        tmdbId: (j['tmdbId'] as num).toInt(),
        mediaType: (j['mediaType'] ?? 'movie') as String,
        title: (j['title'] ?? '') as String,
        posterPath: j['posterPath'] as String?,
        status: (j['status'] ?? 'avoir') as String,
        rating: (j['rating'] as num?)?.toInt(),
        review: j['review'] as String?,
      );
}