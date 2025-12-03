import '../entities/menu_item.dart';

/// Abstraction for restaurant menu & ordering operations.
abstract class RestaurantRepository {
  /// Stream all menu items with live updates.
  Stream<List<MenuItem>> watchMenu();

  Future<MenuItem?> getItemById(String id);

  /// Admin: create or update a menu item.
  Future<void> upsertMenuItem(MenuItem item);

  /// Admin: delete a menu item.
  Future<void> deleteMenuItem(String id);
}




