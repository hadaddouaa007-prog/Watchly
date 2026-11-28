import '../models/media_item.dart';
import 'api_client.dart';

class TmdbService {
  final ApiClient api;
  TmdbService(this.api);

  List<MediaItem> _parse(dynamic data, {String? type}) {
    final results = (data['results'] as List?) ?? [];
    return results
        .map((e) => MediaItem.fromJson(Map<String, dynamic>.from(e), type: type))
        .toList();
  }

  Future<List<MediaItem>> popular(String type, {int page = 1}) async {
    final data = await api.get('/api/tmdb/$type/popular', query: {'page': '$page'});
    return _parse(data, type: type);
  }

  Future<List<MediaItem>> search(String query, {int page = 1}) async {
    final data = await api.get('/api/tmdb/search',
        query: {'query': query, 'page': '$page'});
    return _parse(data);
  }

  Future<Map<String, dynamic>> details(String type, int id) async {
    final data = await api.get('/api/tmdb/$type/$id');
    return Map<String, dynamic>.from(data);
  }
}