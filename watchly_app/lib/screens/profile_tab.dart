import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'stats_screen.dart';
class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 40,
              child: Text(
                auth.username.isEmpty ? '?' : auth.username[0].toUpperCase(),
                style: const TextStyle(fontSize: 32),
              ),
            ),
            const SizedBox(height: 16),
            Text(auth.username, style: Theme.of(context).textTheme.headlineSmall),
            Text(auth.email, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 32),
            OutlinedButton.icon(
  onPressed: () => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const StatsScreen()),
  ),
  icon: const Icon(Icons.bar_chart),
  label: const Text('Mes statistiques'),
),
const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => context.read<AuthProvider>().logout(),
              icon: const Icon(Icons.logout),
              label: const Text('Se déconnecter'),
            ),
            const SizedBox(height: 32),
            const Text('Ce produit utilise l\'API TMDB mais n\'est ni approuvé ni certifié par TMDB.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}