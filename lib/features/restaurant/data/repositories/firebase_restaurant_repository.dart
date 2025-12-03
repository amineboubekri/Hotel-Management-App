import '../../domain/entities/menu_item.dart';
import '../../domain/repositories/restaurant_repository.dart';
import '../datasources/restaurant_remote_data_source.dart';

/// Firestore-backed implementation of [RestaurantRepository].
class FirebaseRestaurantRepository implements RestaurantRepository {
  FirebaseRestaurantRepository(this._remote);

  final RestaurantRemoteDataSource _remote;

  @override
  Stream<List<MenuItem>> watchMenu() => _remote.watchMenu();

  @override
  Future<MenuItem?> getItemById(String id) => _remote.getItemById(id);

  @override
  Future<void> upsertMenuItem(MenuItem item) => _remote.upsertMenuItem(item);

  @override
  Future<void> deleteMenuItem(String id) => _remote.deleteMenuItem(id);
}




