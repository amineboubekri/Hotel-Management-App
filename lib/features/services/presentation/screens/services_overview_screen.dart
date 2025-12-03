import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/service_request.dart';

/// Entry point for generic hotel services (spa, laundry, taxi, room service).
///
/// Shows service categories and navigates to request forms.
class ServicesOverviewScreen extends StatelessWidget {
  const ServicesOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cards = [
      _ServiceCardConfig(
        type: ServiceType.spa,
        icon: Icons.spa_outlined,
        title: 'Spa',
        description: 'Book massages, sauna, and wellness treatments.',
      ),
      _ServiceCardConfig(
        type: ServiceType.laundry,
        icon: Icons.local_laundry_service_outlined,
        title: 'Laundry',
        description: 'Request laundry and dry cleaning for your garments.',
      ),
      _ServiceCardConfig(
        type: ServiceType.taxi,
        icon: Icons.local_taxi,
        title: 'Taxi',
        description: 'Arrange airport pickups and city transportation.',
      ),
      _ServiceCardConfig(
        type: ServiceType.roomService,
        icon: Icons.room_service_outlined,
        title: 'Room Service',
        description: 'Order food and amenities directly to your room.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Services'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: cards.length,
        itemBuilder: (context, index) {
          final card = cards[index];
          return _ServiceCard(
            config: card,
            onTap: () {
              context.pushNamed(
                'service-request-form',
                pathParameters: <String, String>{
                  'type': card.type.asString,
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _ServiceCardConfig {
  const _ServiceCardConfig({
    required this.type,
    required this.icon,
    required this.title,
    required this.description,
  });

  final ServiceType type;
  final IconData icon;
  final String title;
  final String description;
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.config,
    required this.onTap,
  });

  final _ServiceCardConfig config;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(config.icon, size: 32),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        config.title,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        config.description,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}



