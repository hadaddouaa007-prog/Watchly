import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config.dart';
import '../models/library_item.dart';
import '../providers/auth_provider.dart';
import '../services/films_service.dart';
import '../services/library_events.dart';
import 'edit_film_screen.dart';

class LibraryTab extends StatefulWidget {
  const LibraryTab({super.key});

  @override
  State<LibraryTab> createState() => _LibraryTabState();
}

class _LibraryTabState extends State<LibraryTab> {
  late FilmsService _films;
  String? _status; // null = tous
  bool _onlyReviews = false;
  List<LibraryItem> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _films = FilmsService(context.read<AuthProvider>().api);
    libraryChanged.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    libraryChanged.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = await _films.list(status: _status);
      if (!mounted) return;
      setState(() => _items = r);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _setStatus(String? s) {
    _status = s;
    _load();
  }

  Future<void> _open(LibraryItem item) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditFilmScreen(item: item)),
    );
    if (changed == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _onlyReviews
        ? _items.where((i) => (i.review ?? '').trim().isNotEmpty).toList()
        : _items;

    Widget body;
    if (_loading && _items.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            TextButton(onPressed: _load, child: const Text('Réessayer')),
          ],
        ),
      );
    } else if (visible.isEmpty) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            _onlyReviews
                ? 'Aucun avis pour le moment.'
                : 'Rien ici pour le moment. Ajoute des films depuis Découvrir ou Recherche.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: visible.length,
          itemBuilder: (_, i) => _tile(visible[i]),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Ma bibliothèque',
                style: Theme.of(context).textTheme.headlineSmall),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Tous'),
                selected: _status == null,
                onSelected: (_) => _setStatus(null),
              ),
              for (final e in statusLabels.entries) ...[
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(e.value),
                  selected: _status == e.key,
                  onSelected: (_) => _setStatus(e.key),
                ),
              ],
              const SizedBox(width: 16),
              FilterChip(
                avatar: const Icon(Icons.rate_review_outlined, size: 18),
                label: const Text('Avec avis'),
                selected: _onlyReviews,
                onSelected: (v) => setState(() => _onlyReviews = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(child: body),
      ],
    );
  }

  Widget _tile(LibraryItem item) {
    final url = imageUrl(item.posterPath, size: 'w185');
    final hasReview = (item.review ?? '').trim().isNotEmpty;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _open(item),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 56,
                  height: 84,
                  child: url == null
                      ? Container(color: Colors.black26, child: const Icon(Icons.movie))
                      : Image.network(url,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(color: Colors.black26)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(statusLabels[item.status] ?? item.status,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.primary)),
                        if (item.rating != null) ...[
                          const SizedBox(width: 12),
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          Text(' ${item.rating}/10'),
                        ],
                      ],
                    ),
                    if (hasReview) ...[
                      const SizedBox(height: 4),
                      Text(item.review!.trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}