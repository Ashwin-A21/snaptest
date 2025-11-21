import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart'; // For generating IDs if you want to do it here, though often done in ChatScreen

part 'message_model.g.dart'; // This line is crucial for Hive code generation

// --- MessageStatus Enum and Adapter ---
@HiveType(typeId: 1) // Ensure this typeId is unique (e.g., 1 if MessageModel uses 0)
enum MessageStatus {
  @HiveField(0)
  sending,

  @HiveField(1)
  sent,

  @HiveField(2)
  delivered,

  @HiveField(3)
  read, // For text messages, or when media is opened by recipient

  @HiveField(4)
  failed,
}

// Adapter for MessageStatus (Hive needs this to store/retrieve the enum)
// Note: While you can define the adapter here, if you use build_runner correctly
// for the enum itself with @HiveType and @HiveField on its values,
// build_runner *should* generate an adapter for the enum too.
// However, explicitly defining it gives more control or helps if auto-generation isn't working as expected for enums.
// For latest Hive versions, annotating the enum itself as shown above is preferred.
// If build_runner generates `MessageStatusAdapter` in the .g.dart file, you don't need to write this manually.
// Let's assume for now that build_runner handles it or you have it defined elsewhere.
// If not, you'd add:
/*
class MessageStatusAdapter extends TypeAdapter<MessageStatus> {
  @override
  final int typeId = 1; // Must match @HiveType typeId for the enum

  @override
  MessageStatus read(BinaryReader reader) {
    return MessageStatus.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, MessageStatus obj) {
    writer.writeByte(obj.index);
  }
}
*/


// --- MessageModel Class ---
@HiveType(typeId: 0) // Ensure this typeId is unique across all Hive types (e.g., 0)
class MessageModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String content; // For text, or placeholder like "Tap to view Snap"

  @HiveField(2)
  final String type; // e.g., 'text', 'snap_placeholder', 'image_placeholder'

  @HiveField(3)
  final bool isSender;

  @HiveField(4)
  final DateTime timestamp;

  @HiveField(5)
  MessageStatus status;
  
  
  
  
  // For sent, delivered, read status

  

  @HiveField(7)
  bool isOpenedByCurrentUser; // Tracks if the media was opened by the current viewing user (receiver opening it)

  @HiveField(8)
  bool isOpenedByRecipient; // Tracks (for the sender) if the recipient has opened the media

  // Constructor
  MessageModel({
    required this.id,
    required this.content,
    required this.type,
    required this.isSender,
    required this.timestamp,
    this.status = MessageStatus.sent, // Default status when creating a message
    this.isOpenedByCurrentUser = false,
    this.isOpenedByRecipient = false,
  });

  // Helper getter to easily check if the message is a media type
  bool get isMedia {
    return type == 'snap_placeholder' || type == 'image_placeholder';
  }

  // Optional: Factory constructor for convenience if you want to generate ID here
  factory MessageModel.create({
    required String content,
    required String type,
    required bool isSender,
    MessageStatus status = MessageStatus.sent,
    String? mediaPath,
  }) {
    return MessageModel(
      id: const Uuid().v4(), // Generate a unique ID
      content: content,
      type: type,
      isSender: isSender,
      timestamp: DateTime.now(),
      status: status,

    );
  }
}
