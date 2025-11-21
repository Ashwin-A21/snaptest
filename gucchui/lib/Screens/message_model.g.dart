// // GENERATED CODE - DO NOT MODIFY BY HAND
//
// part of 'message_model.dart';
//
// // **************************************************************************
// // TypeAdapterGenerator
// // **************************************************************************
//
// import '../Models/message_model.dart';
//
// class MessageModelAdapter extends TypeAdapter<MessageModel> {
//   @override
//   final int typeId = 0;
//
//   @override
//   MessageModel read(BinaryReader reader) {
//     return MessageModel(
//       id: reader.readString(),
//       content: reader.readString(),
//       type: reader.readString(),
//       isSender: reader.readBool(),
//       timestamp: reader.readDateTime(),
//     );
//   }
//
//   @override
//   void write(BinaryWriter writer, MessageModel obj) {
//     writer.writeString(obj.id);
//     writer.writeString(obj.content);
//     writer.writeString(obj.type);
//     writer.writeBool(obj.isSender);
//     writer.writeDateTime(obj.timestamp);
//   }
// }
