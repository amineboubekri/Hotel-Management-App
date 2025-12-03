import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/restaurant_providers.dart';
import '../widgets/menu_item_tile.dart';

/// Entry point for the Restaurant / Food Ordering feature.
///
/// Shows menu items grouped by category and a simple cart placeholder.
class RestaurantOverviewScreen extends ConsumerWidget {
  const RestaurantOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menuAsync = ref.watch(menuStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant'),
      ),
      body: menuAsync.when(
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('Menu will appear here once items are added.'),
            );
          }

          // Group by category.
          final Map<String, List<dynamic>> byCategory = {};
          for (final item in items) {
            byCategory.putIfAbsent(item.category, () => []).add(item);
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (final entry in byCategory.entries) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 4,
                  ),
                  child: Text(
                    entry.key,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                ...entry.value.map(
                  (item) => MenuItemTile(
                    item: item,
                    onAddToCart: () {
                      // TODO: hook into cart provider.
                    },
                  ),
                ),
              ],
              const SizedBox(height: 80),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text('Failed to load menu: $error'),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.shopping_bag_outlined),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Cart – coming soon'),
            ),
            ElevatedButton(
              onPressed: null, // TODO: enable when cart implemented.
              child: const Text('View cart'),
            ),
          ],
        ),
      ),
    );
  }
}



