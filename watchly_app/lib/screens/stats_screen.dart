import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/library_item.dart';
import '../providers/auth_provider.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Map<String, dynamic>> _load() async {
    final data = await context.read<AuthProvider>().api.get('/api/stats');
    return Map<String, dynamic>.from(data);
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future.catchError((_) => <String, dynamic>{});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes statistiques')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const SizedBox(height: 80),
                  const Icon(Icons.cloud_off, size: 48),
                  const SizedBox(height: 12),
                  Text('${snap.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: _refresh,
                      child: const Text('Réessayer'),
                    ),
                  ),
                ],
              ),
            );
          }

          final d = snap.data!;
          final moyenne = (d['noteMoyenne'] as num?)?.toDouble() ?? 0;
          final counts = {
            'avoir': (d['avoir'] as num?)?.toInt() ?? 0,
            'encours': (d['encours'] as num?)?.toInt() ?? 0,
            'vu': (d['vu'] as num?)?.toInt() ?? 0,
          };
          final total = counts.values.fold<int>(0, (a, b) => a + b);

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Text('Note moyenne'),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 36,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              moyenne == 0 ? '—' : moyenne.toStringAsFixed(1),
                              style: Theme.of(context).textTheme.displayMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            if (moyenne != 0)
                              const Padding(
                                padding: EdgeInsets.only(top: 18, left: 4),
                                child: Text('/ 10'),
                              ),
                          ],
                        ),
                        if (moyenne == 0)
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              'Aucune note pour le moment',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Répartition par statut',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$total titre(s) dans ta bibliothèque',
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(height: 16),
                        for (final e in statusLabels.entries) ...[
                          Row(
                            children: [
                              Expanded(child: Text(e.value)),
                              Text(
                                '${counts[e.key]}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              minHeight: 10,
                              value: total == 0 ? 0 : counts[e.key]! / total,
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Statistiques calculées par le service SOAP StatistiquesFilms.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
