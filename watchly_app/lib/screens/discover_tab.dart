import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/media_item.dart';
import '../providers/auth_provider.dart';
import '../services/tmdb_service.dart';
import '../widgets/poster_card.dart';

class DiscoverTab extends StatefulWidget {
  const DiscoverTab({super.key});

  @override
  State<DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<DiscoverTab> {
  late TmdbService _tmdb;
  String _type = 'movie';
  final List<MediaItem> _items = [];
  int _page = 1;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tmdb = TmdbService(context.read<AuthProvider>().api);
    _load(reset: true);
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
      if (reset) {
        _items.clear();
        _page = 1;
      }
    });
    try {
      final more = await _tmdb.popular(_type, page: _page);
      if (!mounted) return;
      setState(() {
        _items.addAll(more);
        _page++;
      });
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'movie', label: Text('Films'), icon: Icon(Icons.movie)),
              ButtonSegment(value: 'tv', label: Text('Séries'), icon: Icon(Icons.tv)),
            ],
            selected: {_type},
            onSelectionChanged: (s) {
              _type = s.first;
              _load(reset: true);
            },
          ),
        ),
        Expanded(
          child: _items.isEmpty
              ? Center(
                  child: _loading
                      ? const CircularProgressIndicator()
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_error ?? 'Aucun résultat'),
                            TextButton(
                                onPressed: () => _load(reset: true),
                                child: const Text('Réessayer')),
                          ],
                        ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 180,
                    childAspectRatio: 0.52,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _items.length + 1,
                  itemBuilder: (_, i) {
                    if (i < _items.length) return PosterCard(item: _items[i]);
                    return Center(
                      child: _loading
                          ? const CircularProgressIndicator()
                          : TextButton(
                              onPressed: _load, child: const Text('Charger plus')),
                    );
                  },
                ),
        ),
      ],
    );
  }
}