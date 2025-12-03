import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/menu_item.dart';
import '../models/menu_item_model.dart';

/// Encapsulates Firestore access for restaurant menu items.
class RestaurantRemoteDataSource {
  RestaurantRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _menuCollection =>
      _firestore.collection('restaurant_menu');

  Stream<List<MenuItem>> watchMenu() {
    return _menuCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map(
            (doc) => MenuItemModel.fromJson(doc.data(), doc.id),
          )
          .toList();
    });
  }

  Future<MenuItem?> getItemById(String id) async {
    final doc = await _menuCollection.doc(id).get();
    if (!doc.exists) return null;
    return MenuItemModel.fromJson(doc.data()!, doc.id);
  }

  Future<void> upsertMenuItem(MenuItem item) {
    final model = MenuItemModel(
      id: item.id,
      name: item.name,
      category: item.category,
      price: item.price,
      imageUrl: item.imageUrl,
      description: item.description,
      isAvailable: item.isAvailable,
    );

    return _menuCollection.doc(item.id).set(model.toJson());
  }

  Future<void> deleteMenuItem(String id) {
    return _menuCollection.doc(id).delete();
  }
}




