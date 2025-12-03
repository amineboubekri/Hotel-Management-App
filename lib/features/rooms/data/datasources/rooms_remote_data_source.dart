import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/room.dart';
import '../models/room_model.dart';

/// Encapsulates all Firestore access for rooms.
class RoomsRemoteDataSource {
  RoomsRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _roomsCollection =>
      _firestore.collection('rooms');

  Stream<List<Room>> watchAllRooms() {
    return _roomsCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map(
            (doc) => RoomModel.fromJson(doc.data(), doc.id),
          )
          .toList();
    });
  }

  Future<Room?> getRoomById(String id) async {
    final doc = await _roomsCollection.doc(id).get();
    if (!doc.exists) return null;
    return RoomModel.fromJson(doc.data()!, doc.id);
  }

  Future<void> upsertRoom(Room room) {
    final model = RoomModel(
      id: room.id,
      name: room.name,
      type: room.type,
      pricePerNight: room.pricePerNight,
      capacity: room.capacity,
      isAvailable: room.isAvailable,
      imageUrls: room.imageUrls,
      amenities: room.amenities,
    );

    return _roomsCollection.doc(room.id).set(model.toJson());
  }

  Future<void> deleteRoom(String id) {
    return _roomsCollection.doc(id).delete();
  }
}




