import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/datasources/rooms_remote_data_source.dart';
import '../data/repositories/firebase_room_repository.dart';
import '../domain/entities/room.dart';
import '../domain/repositories/room_repository.dart';

/// Provides the [RoomRepository] implementation.
final roomRepositoryProvider = Provider<RoomRepository>((ref) {
  final remote = RoomsRemoteDataSource();
  return FirebaseRoomRepository(remote);
});

/// Live list of all rooms.
final roomsStreamProvider = StreamProvider<List<Room>>((ref) {
  final repo = ref.watch(roomRepositoryProvider);
  return repo.watchAllRooms();
});

/// One-shot provider for a single room by id.
final roomByIdProvider =
    FutureProvider.family<Room?, String>((ref, roomId) async {
  final repo = ref.watch(roomRepositoryProvider);
  return repo.getRoomById(roomId);
});




