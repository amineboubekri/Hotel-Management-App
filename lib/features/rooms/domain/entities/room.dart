/// Domain entity representing a hotel room.
class Room {
  const Room({
    required this.id,
    required this.name,
    required this.type,
    required this.pricePerNight,
    required this.capacity,
    required this.isAvailable,
    required this.imageUrls,
    required this.amenities,
  });

  final String id;
  final String name;
  final String type; // e.g. Deluxe Suite, Standard, Family
  final double pricePerNight;
  final int capacity;
  final bool isAvailable;
  final List<String> imageUrls;
  final List<String> amenities;
}




