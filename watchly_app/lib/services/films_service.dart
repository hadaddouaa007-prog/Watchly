import '../models/library_item.dart';
import 'api_client.dart';

class FilmsService {
  final ApiClient api;
  FilmsService(this.api);

  Future<List<LibraryItem>> list({String? status}) async {
    final data = await api.get('/api/films',
        query: status == null ? null : {'statut': status});
    return (data as List)
        .map((e) => LibraryItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> update(String id,
      {required String status, int? rating, String? review}) {
    return api.put('/api/films/$id',
        body: {'status': status, 'rating': rating, 'review': review});
  }

  Future<void> delete(String id) => api.delete('/api/films/$id');
}