import 'package:grpc/grpc.dart';

// Once you run `protoc --dart_out=grpc:lib/generated proto/notes.proto`,
// these imports will resolve. They are committed alongside `notes.proto`.
//
// import '../generated/notes.pbgrpc.dart';

/// Thin wrapper around the generated gRPC client. Keeping the channel and
/// stub creation in one place so screens don't have to know about transport.
class NotesService {
  NotesService({String host = 'localhost', int port = 50051})
      : _channel = ClientChannel(
          host,
          port: port,
          options: const ChannelOptions(
            credentials: ChannelCredentials.insecure(),
          ),
        );

  final ClientChannel _channel;

  // late final NotesServiceClient _stub = NotesServiceClient(_channel);

  Future<void> shutdown() => _channel.shutdown();

  // Stub methods will be added once protobuf codegen has been run.
  // Example:
  //
  //   Future<Note> createNote(String title, String body) {
  //     return _stub.createNote(
  //       CreateNoteRequest(title: title, body: body),
  //     );
  //   }
  //
  //   Stream<Note> listNotes({int limit = 50}) {
  //     return _stub.listNotes(ListNotesRequest(limit: limit));
  //   }
  //
  //   Stream<NoteUpdate> watchNotes(Stream<WatchEvent> events) {
  //     return _stub.watchNotes(events);
  //   }
}
