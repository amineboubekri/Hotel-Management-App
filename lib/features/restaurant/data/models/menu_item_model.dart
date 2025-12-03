import '../../domain/entities/menu_item.dart';

/// Data model for [MenuItem] persisted in Firestore.
class MenuItemModel extends MenuItem {
  const MenuItemModel({
    required super.id,
    required super.name,
    required super.category,
    required super.price,
    required super.imageUrl,
    required super.description,
    required super.isAvailable,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json, String id) {
    return MenuItemModel(
      id: id,
      name: json['name'] as String? ?? '',
      category: json['category'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'] as String?,
      description: json['description'] as String? ?? '',
      isAvailable: json['isAvailable'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'category': category,
      'price': price,
      'imageUrl': imageUrl,
      'description': description,
      'isAvailable': isAvailable,
    };
  }
}




