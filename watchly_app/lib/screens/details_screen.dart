import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config.dart';
import '../providers/auth_provider.dart';
import '../services/api_client.dart';
import '../services/tmdb_service.dart';
import '../services/library_events.dart';
class DetailsScreen extends StatefulWidget {
  final String type;
  final int id;
  const DetailsScreen({super.key, required this.type, required this.id});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Map<String, dynamic>> _load() =>
      TmdbService(context.read<AuthProvider>().api).details(widget.type, widget.id);

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _add(Map<String, dynamic> d, String status) async {
    final api = context.read<AuthProvider>().api;
    try {
      await api.post('/api/films', body: {
        'tmdbId': widget.id,
        'mediaType': widget.type,
        'title': (d['title'] ?? d['name'] ?? '') as String,
        'posterPath': d['poster_path'],
        'status': status,
      });
      _snack('Ajouté à ta bibliothèque');
      libraryChanged.value++;
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  void _chooseStatus(Map<String, dynamic> d) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Ajouter à ma bibliothèque',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            for (final s in const [
              ['avoir', 'À voir', Icons.bookmark_add_outlined],
              ['encours', 'En cours', Icons.play_circle_outline],
              ['vu', 'Vu', Icons.check_circle_outline],
            ])
              ListTile(
                leading: Icon(s[2] as IconData),
                title: Text(s[1] as String),
                onTap: () {
                  Navigator.pop(context);
                  _add(d, s[0] as String);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${snap.error}', textAlign: TextAlign.center),
                  TextButton(
                    onPressed: () => setState(() => _future = _load()),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }
          final d = snap.data!;
          final title = (d['title'] ?? d['name'] ?? '') as String;
          final date = (d['release_date'] ?? d['first_air_date'] ?? '') as String;
          final genres = ((d['genres'] as List?) ?? []).map((g) => g['name']).join(' • ');
          final rating = (d['vote_average'] as num?)?.toDouble() ?? 0;
          final overview = (d['overview'] as String?) ?? '';
          final url = imageUrl(d['poster_path'] as String?, size: 'w500');
          final extra = widget.type == 'movie'
              ? (d['runtime'] != null ? '${d['runtime']} min' : '')
              : (d['number_of_seasons'] != null ? '${d['number_of_seasons']} saison(s)' : '');

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 130,
                      height: 195,
                      child: url == null
                          ? Container(color: Colors.black26, child: const Icon(Icons.movie, size: 40))
                          : Image.network(url, fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(color: Colors.black26)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                        Text([if (date.length >= 4) date.substring(0, 4), if (extra.isNotEmpty) extra].join(' • ')),
                        const SizedBox(height: 6),
                        Text(genres, style: const TextStyle(color: Colors.grey)),
                        const SizedBox(height: 8),
                        Row(children: [
                          const Icon(Icons.star, color: Colors.amber, size: 18),
                          const SizedBox(width: 4),
                          Text('${rating.toStringAsFixed(1)} / 10'),
                        ]),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => _chooseStatus(d),
                icon: const Icon(Icons.add),
                label: const Text('Ajouter à ma bibliothèque'),
              ),
              const SizedBox(height: 20),
              Text('Résumé', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(overview.isEmpty ? 'Aucun résumé disponible.' : overview),
            ],
          );
        },
      ),
    );
  }
}