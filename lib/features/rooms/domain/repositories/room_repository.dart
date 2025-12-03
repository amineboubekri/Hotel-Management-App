import '../entities/room.dart';

/// Abstraction for room-related operations.
abstract class RoomRepository {
  /// Stream all rooms with live updates.
  Stream<List<Room>> watchAllRooms();

  /// Get a single room by id (one-shot).
  Future<Room?> getRoomById(String id);

  /// Admin: create or update a room.
  Future<void> upsertRoom(Room room);

  /// Admin: delete a room.
  Future<void> deleteRoom(String id);
}




