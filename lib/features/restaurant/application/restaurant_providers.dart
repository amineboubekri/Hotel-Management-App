import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/datasources/restaurant_remote_data_source.dart';
import '../data/repositories/firebase_restaurant_repository.dart';
import '../domain/entities/menu_item.dart';
import '../domain/repositories/restaurant_repository.dart';

/// Provides the [RestaurantRepository] implementation.
final restaurantRepositoryProvider = Provider<RestaurantRepository>((ref) {
  final remote = RestaurantRemoteDataSource();
  return FirebaseRestaurantRepository(remote);
});

/// Live list of all menu items.
final menuStreamProvider = StreamProvider<List<MenuItem>>((ref) {
  final repo = ref.watch(restaurantRepositoryProvider);
  return repo.watchMenu();
});




