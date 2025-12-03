import '../../domain/entities/room.dart';

/// Data model for [Room] persisted in Firestore.
class RoomModel extends Room {
  const RoomModel({
    required super.id,
    required super.name,
    required super.type,
    required super.pricePerNight,
    required super.capacity,
    required super.isAvailable,
    required super.imageUrls,
    required super.amenities,
  });

  factory RoomModel.fromJson(Map<String, dynamic> json, String id) {
    return RoomModel(
      id: id,
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? '',
      pricePerNight: (json['pricePerNight'] as num?)?.toDouble() ?? 0.0,
      capacity: json['capacity'] as int? ?? 1,
      isAvailable: json['isAvailable'] as bool? ?? true,
      imageUrls: (json['imageUrls'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
      amenities: (json['amenities'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const <String>[],
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'type': type,
      'pricePerNight': pricePerNight,
      'capacity': capacity,
      'isAvailable': isAvailable,
      'imageUrls': imageUrls,
      'amenities': amenities,
    };
  }
}




