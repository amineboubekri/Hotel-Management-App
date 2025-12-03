import '../../domain/entities/room.dart';
import '../../domain/repositories/room_repository.dart';
import '../datasources/rooms_remote_data_source.dart';

/// Firebase / Firestore implementation of [RoomRepository].
class FirebaseRoomRepository implements RoomRepository {
  FirebaseRoomRepository(this._remote);

  final RoomsRemoteDataSource _remote;

  @override
  Stream<List<Room>> watchAllRooms() => _remote.watchAllRooms();

  @override
  Future<Room?> getRoomById(String id) => _remote.getRoomById(id);

  @override
  Future<void> upsertRoom(Room room) => _remote.upsertRoom(room);

  @override
  Future<void> deleteRoom(String id) => _remote.deleteRoom(id);
}




