import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/activity.dart';
import '../models/activity_category.dart' show ActivityCategoryX;
import '../providers/activity_provider.dart';
import '../widgets/activity_card.dart';
import '../widgets/category_chip_bar.dart';
import '../widgets/empty_state.dart';
import 'activity_detail_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';
  ActivityCategoryX? _filter;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ActivityProvider>();
    final all = provider.activities;
    final visible = all.where((a) {
      if (_filter != null && a.category != _filter) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return a.title.toLowerCase().contains(q) ||
          a.description.toLowerCase().contains(q) ||
          a.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('GeoTodo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(96),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search activities…',
                    isDense: true,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: 8),
                CategoryChipBar(
                  selected: _filter,
                  onChanged: (c) => setState(() => _filter = c),
                ),
              ],
            ),
          ),
        ),
      ),
      body: visible.isEmpty
          ? EmptyState(
              icon: _query.isNotEmpty || _filter != null
                  ? Icons.search_off
                  : Icons.event_note,
              title: _query.isNotEmpty || _filter != null
                  ? 'No matches'
                  : 'No activities yet',
              message: _query.isNotEmpty || _filter != null
                  ? 'Try a different search or filter.'
                  : 'Tap + to add your first activity.',
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 6),
              itemCount: visible.length,
              itemBuilder: (context, i) {
                final a = visible[i];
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ActivityDetailScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}
