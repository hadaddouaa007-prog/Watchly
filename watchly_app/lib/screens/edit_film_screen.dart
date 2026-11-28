import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/library_item.dart';
import '../providers/auth_provider.dart';
import '../services/api_client.dart';
import '../services/films_service.dart';
import '../services/library_events.dart';

class EditFilmScreen extends StatefulWidget {
  final LibraryItem item;
  const EditFilmScreen({super.key, required this.item});

  @override
  State<EditFilmScreen> createState() => _EditFilmScreenState();
}

class _EditFilmScreenState extends State<EditFilmScreen> {
  late FilmsService _films;
  late String _status;
  int? _rating;
  late TextEditingController _review;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _films = FilmsService(context.read<AuthProvider>().api);
    _status = widget.item.status;
    _rating = widget.item.rating;
    _review = TextEditingController(text: widget.item.review ?? '');
  }

  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final text = _review.text.trim();
      await _films.update(widget.item.id,
          status: _status, rating: _rating, review: text.isEmpty ? null : text);
      libraryChanged.value++;
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      _snack(e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer ?'),
        content: Text('Retirer « ${widget.item.title} » de ta bibliothèque ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await _films.delete(widget.item.id);
      libraryChanged.value++;
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      _snack(e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Supprimer',
            icon: const Icon(Icons.delete_outline),
            onPressed: _delete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Statut', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            segments: [
              for (final e in statusLabels.entries)
                ButtonSegment(value: e.key, label: Text(e.value)),
            ],
            selected: {_status},
            onSelectionChanged: (s) => setState(() => _status = s.first),
          ),
          const SizedBox(height: 24),
          Text('Ma note', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var n = 1; n <= 10; n++)
                ChoiceChip(
                  label: Text('$n'),
                  selected: _rating == n,
                  onSelected: (sel) => setState(() => _rating = sel ? n : null),
                ),
            ],
          ),
          const SizedBox(height: 4),
          const Text('Touche la note choisie pour l\'enlever.',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 24),
          Text('Mon avis', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          TextField(
            controller: _review,
            maxLines: 5,
            maxLength: 1000,
            decoration: const InputDecoration(
              hintText: 'Qu\'as-tu pensé de ce film ?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}