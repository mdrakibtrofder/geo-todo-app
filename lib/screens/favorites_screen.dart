import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/activity_provider.dart';
import '../widgets/activity_card.dart';
import '../widgets/empty_state.dart';
import 'activity_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ActivityProvider>();
    final favs = provider.activities.where((a) => a.isFavorite).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favs.isEmpty
          ? const EmptyState(
              icon: Icons.star_border,
              title: 'No favorites',
              message: 'Tap the star on an activity to favorite it.',
            )
          : ListView.builder(
              itemCount: favs.length,
              itemBuilder: (context, i) {
                final a = favs[i];
                return ActivityCard(
                  activity: a,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ActivityDetailScreen(id: a.id),
                    ),
                  ),
                  onToggleComplete: () => provider.toggleComplete(a.id),
                  onToggleFavorite: () => provider.toggleFavorite(a.id),
                );
              },
            ),
    );
  }
}
