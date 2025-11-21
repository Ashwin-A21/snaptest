import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart'; // For date formatting
import 'package:camera/camera.dart';

// Project-specific imports - ****** ADJUST THESE PATHS TO MATCH YOUR PROJECT ******
import '../Models/message_model.dart';

// Assuming these helpers are in the same directory as chat_screen.dart
// If not, adjust the paths accordingly (e.g., '../widgets/snap_input_bar.dart')
import 'media_view.dart';
import 'message_bibble.dart';
import 'call_screen.dart';

class ChatmScreen extends StatefulWidget {
  const ChatmScreen({super.key});

  @override
  State<ChatmScreen> createState() => _ChatmScreenState();
}

class _ChatmScreenState extends State<ChatmScreen> {
  late Box<MessageModel> messageBox;
  final ScrollController _scrollController = ScrollController();
  List<CameraDescription> _cameras = []; // To be passed to SnapInputBar

  final String _otherUserName = "Friend";
  final String _otherUserInitials = "FR";

  @override
  void initState() {
    super.initState();
    messageBox = Hive.box<MessageModel>('messages');
    _initializeCamerasForInputBar(); // Initialize cameras to pass to SnapInputBar
    _addInitialMessagesForTesting();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _scrollToBottom(animated: false);
      }
    });
  }

  // This initialization is primarily for SnapInputBar if it doesn't init its own cameras
  Future<void> _initializeCamerasForInputBar() async {
    try {
      _cameras = await availableCameras();
    } on CameraException catch (e) {
      print('Error initializing cameras (for InputBar): ${e.code}\nError Message: ${e.description}');
    }
    if (mounted) {
      setState(() {}); // Rebuild to pass cameras to SnapInputBar
    }
  }

  void _addInitialMessagesForTesting() {
    if (messageBox.isEmpty) {
      Future.delayed(Duration.zero, () {
        if (!mounted) return;
        sendMessage(
          content: "Hey! Received text.",
          type: "text",
          isSender: false,
          status: MessageStatus.read,
          simulateReceive: true,
        );
        sendMessage(
          content: "Hi! Sent text.",
          type: "text",
          isSender: true,
          status: MessageStatus.delivered,
        );
        // To test media, ensure SnapInputBar can provide a valid imagePath
        // For example, after taking a picture:
        // sendMessage(
        //   content: "Tap to view Snap",
        //   type: "snap_placeholder",
        //   isSender: true, // or false if simulating received
        //   imagePath: "valid_path_to_an_image.jpg",
        // );
      });
    }
  }

  void _scrollToBottom({bool animated = true}) {
    if (_scrollController.hasClients && messageBox.isNotEmpty) {
      final position = _scrollController.position.minScrollExtent; // List is reversed
      if (animated) {
        _scrollController.animateTo(
          position,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(position);
      }
    }
  }

  void sendMessage({
    required String content,
    required String type,
    bool isSender = true,
    MessageStatus status = MessageStatus.sent,
    bool simulateReceive = false,
    String? imagePath,
  }) {
    if (!mounted) return;

    final newMessage = MessageModel(
      id: const Uuid().v4(),
      content: content,
      type: type,
      isSender: isSender,
      timestamp: DateTime.now(),
      status: isSender ? status : (type == 'text' ? MessageStatus.read : MessageStatus.delivered),
      // mediaPath: imagePath,
      // isOpenedByCurrentUser: (type == 'text' && !isSender) ? true : false,
      isOpenedByRecipient: false,
    );

    messageBox.add(newMessage).then((_) {
      if (mounted) _scrollToBottom();
      if (isSender && !simulateReceive) {
        _simulateMessageStatusUpdate(newMessage);
      }
    }).catchError((error) {
      print("Error adding message to Hive: $error");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error sending message: $error")),
      );
    });
  }

  void _simulateMessageStatusUpdate(MessageModel message) async {
    if (!message.isSender || !message.isInBox || !mounted) return;

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted || !message.isInBox) return;
    if (message.status == MessageStatus.sent) {
      setState(() { message.status = MessageStatus.delivered; });
      await message.save();
    }

    await Future.delayed(Duration(seconds: message.isMedia ? 7 : 4));
    if (!mounted || !message.isInBox) return;
    if (message.status == MessageStatus.delivered) {
      setState(() {
        if (message.isMedia) {
          message.isOpenedByRecipient = true;
        }
        message.status = MessageStatus.read;
      });
      await message.save();
    }
  }

  // void _handleMediaTap(MessageModel message) async {
  //   if (!mounted) return;
  //
  //   // if (message.mediaPath == null) {
  //   //   print("Media path is null for message: ${message.id}. Cannot open.");
  //   //   ScaffoldMessenger.of(context).showSnackBar(
  //   //     const SnackBar(content: Text("Media is not available or path is missing.")),
  //   //   );
  //   //   return;
  //   // }
  //
  //   if (message.isMedia && !message.isSender && !message.isOpenedByCurrentUser) {
  //     await Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //         builder: (context) => MediaViewScreen(
  //           filePath: message.mediaPath!,
  //           messageType: message.type,
  //           onViewed: () {
  //             if (message.isInBox && mounted) {
  //               setState(() {
  //                 // message.isOpenedByCurrentUser = true;
  //                 message.status = MessageStatus.read;
  //               });
  //               message.save().then((_) {
  //                 _simulateRecipientOpenedMedia(message.id);
  //               }).catchError((e) => print("Error saving message after media viewed: $e"));
  //             }
  //           },
  //         ),
  //       ),
  //     );
  //   } else if (message.isMedia && message.isSender) {
  //     await Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //         builder: (context) => MediaViewScreen(
  //           filePath: '',
  //           messageType: message.type,
  //           onViewed: () { /* No status change for sender re-viewing */ },
  //         ),
  //       ),
  //     );
  //   }
  // }

  void _simulateRecipientOpenedMedia(String originalMessageIdToUpdate) async {
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    try {
      MessageModel? messageToUpdate;
      for (var key in messageBox.keys) {
        final msg = messageBox.get(key);
        if (msg != null && msg.id == originalMessageIdToUpdate) {
          messageToUpdate = msg;
          break;
        }
      }

      if (messageToUpdate != null && messageToUpdate.isSender && !messageToUpdate.isOpenedByRecipient) {
        setState(() {
          messageToUpdate!.isOpenedByRecipient = true;
        });
        await messageToUpdate.save();
      }
    } catch (e) {
      print("Error in _simulateRecipientOpenedMedia: $e");
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0.5,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.grey[800], size: 22),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.teal[100],
              child: Text(
                _otherUserInitials,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.teal[700]),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              _otherUserName,
              style: const TextStyle(color: Colors.black87, fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.call_outlined, color: Colors.grey[700], size: 26),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CallScreen(isVideo: false, isCaller: true),
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.videocam_outlined, color: Colors.grey[700], size: 28),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CallScreen(isVideo: true, isCaller: true),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ValueListenableBuilder<Box<MessageModel>>(
              valueListenable: messageBox.listenable(),
              builder: (context, Box<MessageModel> box, _) {
                final List<MessageModel> messages = box.values.toList()
                  ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

                if (messages.isEmpty) {
                  return Center(
                    child: Text(
                      "Say hi! 👋\nTap an icon below to send a Snap!",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[500], fontSize: 16),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.symmetric(vertical: 10.0),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final actualMessageIndexInSortedList = messages.length - 1 - index;
                    final msg = messages[actualMessageIndexInSortedList];

                    bool showAvatar = false;
                    if (!msg.isSender) {
                      if (actualMessageIndexInSortedList == 0 ||
                          messages[actualMessageIndexInSortedList - 1].isSender ||
                          (messages[actualMessageIndexInSortedList - 1].timestamp.difference(msg.timestamp).inMinutes.abs() > 2)) {
                        showAvatar = true;
                      }
                    }

                    // return SnapMessageBubble( // Ensure this widget exists and is imported correctly
                    //   message: msg,
                    //   showSenderAvatar: showAvatar,
                    //   onTapMedia: () => _handleMediaTap(msg),
                    // );
                  },
                );
              },
            ),
          ),
          // CORRECTED SnapInputBar INTEGRATION
          // SnapInputBar(
          //   // cameras: _cameras, // Pass cameras if your SnapInputBar takes them as a parameter
          //   // Your SnapInputBar snippet shows it initializing its own cameras.
          //   // If it expects 'cameras' in its constructor, uncomment and pass _cameras.
          //   onSend: (String contentFromInput, String typeFromInput, {String? imagePathFromInput}) {
          //     // 'contentFromInput' is the first positional arg from SnapInputBar's call
          //     // 'typeFromInput' is the second positional arg
          //     // 'imagePathFromInput' is the named arg
          //     sendMessage(
          //       content: contentFromInput, // Map to the named 'content' param of sendMessage
          //       type: typeFromInput,       // Map to the named 'type' param of sendMessage
          //       imagePath: imagePathFromInput, // Map to the named 'imagePath' param
          //       isSender: true,                // Messages from input bar are by the current sender
          //       // status and simulateReceive will use their defaults in sendMessage
          //     );
          //   },
          // ),
        ],
      ),
    );
  }
}
