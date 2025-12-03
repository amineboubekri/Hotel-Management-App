/// Domain entity representing a restaurant menu item.
class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.isAvailable,
  });

  final String id;
  final String name;
  final String category; // e.g. Starters, Main, Dessert, Drinks
  final double price;
  final String? imageUrl;
  final String description;
  final bool isAvailable;
}




