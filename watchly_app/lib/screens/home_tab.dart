import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/media_item.dart';
import '../providers/auth_provider.dart';
import '../services/tmdb_service.dart';
import '../widgets/poster_card.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late TmdbService _tmdb;
  late Future<List<MediaItem>> _movies;
  late Future<List<MediaItem>> _shows;

  @override
  void initState() {
    super.initState();
    _tmdb = TmdbService(context.read<AuthProvider>().api);
    _load();
  }

  void _load() {
    _movies = _tmdb.popular('movie');
    _shows = _tmdb.popular('tv');
  }

  @override
  Widget build(BuildContext context) {
    final name = context.watch<AuthProvider>().username;
    return RefreshIndicator(
      onRefresh: () async => setState(_load),
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('Bonjour $name 👋',
                style: Theme.of(context).textTheme.headlineSmall),
          ),
          const SizedBox(height: 16),
          _Row(title: 'Films populaires', future: _movies, onRetry: () => setState(_load)),
          const SizedBox(height: 16),
          _Row(title: 'Séries populaires', future: _shows, onRetry: () => setState(_load)),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String title;
  final Future<List<MediaItem>> future;
  final VoidCallback onRetry;
  const _Row({required this.title, required this.future, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(title, style: Theme.of(context).textTheme.titleMedium),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 250,
          child: FutureBuilder<List<MediaItem>>(
            future: future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text('${snap.error}', textAlign: TextAlign.center),
                      ),
                      TextButton(onPressed: onRetry, child: const Text('Réessayer')),
                    ],
                  ),
                );
              }
              final items = snap.data!;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) => PosterCard(item: items[i], width: 130),
              );
            },
          ),
        ),
      ],
    );
  }
}