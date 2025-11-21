import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

/// MESSAGE MODEL
class Message {
  final String content;
  final bool isImage;
  final bool isMe;
  final DateTime timestamp;

  Message({
    required this.content,
    required this.isImage,
    required this.isMe,
    required this.timestamp,
  });
}

/// CHAT SCREEN DATA PROVIDER
class ChatScreenData extends ChangeNotifier {
  final List<Message> _messages = [];
  final ImagePicker _picker = ImagePicker();

  List<Message> get messages => _messages;

  void sendMessage(String text) {
    if (text.trim().isEmpty) return;
    _messages.add(Message(
      content: text,
      isImage: false,
      isMe: true,
      timestamp: DateTime.now(),
    ));
    notifyListeners();
  }

  void sendImage(String path) {
    _messages.add(Message(
      content: path,
      isImage: true,
      isMe: true,
      timestamp: DateTime.now(),
    ));
    notifyListeners();
  }

  Future<void> pickImage(BuildContext context, bool fromCamera) async {
    final XFile? pickedFile = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery);
    if (pickedFile != null) {
      sendImage(pickedFile.path);
    }
  }

  final List<Map<String, dynamic>> attachmentOptions = [
    {'icon': Icons.photo_library, 'label': 'Photos & Videos'},
    {'icon': Icons.insert_drive_file, 'label': 'Document'},
    {'icon': Icons.headset_mic, 'label': 'Audio'},
    {'icon': Icons.location_on, 'label': 'Location'},
    {'icon': Icons.person, 'label': 'Contact'},
    {'icon': Icons.bar_chart, 'label': 'Poll'},
    {'icon': Icons.payment, 'label': 'Payment'},
  ];

  final String chatFriendName = 'Akhil Frnd';
  final String friendAvatarUrl =
      "assets/images/frnd.jpg";
  final String userAvatarUrl =
      "assets/images/frnd.jpg";}

/// CHAT APP BAR
class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String friendName;
  final String friendAvatarUrl;

  const ChatAppBar({
    required this.friendName,
    required this.friendAvatarUrl,
    super.key,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.deepPurple),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: <Widget>[
          CircleAvatar(
            backgroundImage: AssetImage(friendAvatarUrl),
            radius: 20.0,
          ),
          const SizedBox(width: 10.0),
          Text(
            friendName,
            style: const TextStyle(color: Colors.black, fontSize: 18.0),
          ),
        ],
      ),
      actions: const [
        Icon(Icons.phone, color: Colors.deepPurple),
        SizedBox(width: 10),
        Icon(Icons.videocam, color: Colors.deepPurple),
        SizedBox(width: 10),
        Icon(Icons.more_vert, color: Colors.deepPurple),
      ],
    );
  }
}

/// MESSAGE INPUT BAR
class MessageInputBar extends StatefulWidget {
  final String userAvatarUrl;
  final VoidCallback onAttachmentPressed;

  const MessageInputBar({
    required this.userAvatarUrl,
    required this.onAttachmentPressed,
    super.key,
  });

  @override
  State<MessageInputBar> createState() => _MessageInputBarState();
}

class _MessageInputBarState extends State<MessageInputBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final chatData = Provider.of<ChatScreenData>(context, listen: false);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      color: Colors.white,
      child: Row(
        children: <Widget>[

          InkWell(
            onTap: () => showStickersBottomSheet(context),

            child: CircleAvatar(
              backgroundImage: AssetImage(widget.userAvatarUrl),
              radius: 20.0,
            ),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(25.0),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Message',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16.0),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.attach_file, color: Colors.grey),
                    onPressed: widget.onAttachmentPressed,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.emoji_emotions, color: Colors.deepPurple),
            onPressed: () {
              chatData.sendMessage(_controller.text);
              _controller.clear();
            },
          ),
          IconButton(
            icon: const Icon(Icons.send, color: Colors.deepPurple),
            onPressed: () {
              chatData.sendMessage(_controller.text);
              _controller.clear();
            },
          ),
        ],
      ),
    );
  }
}



void showStickersBottomSheet(BuildContext context) {
  final chatData = Provider.of<ChatScreenData>(context, listen: false);

  final List<String> stickers = List.generate(
    15,
        (index) => "assets/images/snicker.jpg",
  );

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.4,
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text(
                "Select a Sticker",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: stickers.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      final selected = stickers[index]; // fixed
                      chatData.sendImage(selected);
                      Navigator.pop(context);
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(stickers[index], fit: BoxFit.cover),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}




/// SHOW ATTACHMENT BOTTOM SHEET
void showAttachmentSheet(BuildContext context) {
  final chatData = Provider.of<ChatScreenData>(context, listen: false);

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          shrinkWrap: true,
          itemCount: chatData.attachmentOptions.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.8,
          ),
          itemBuilder: (context, index) {
            final option = chatData.attachmentOptions[index];
            return GestureDetector(
              onTap: () {
                if (option['label'] == 'Photos & Videos') {
                  Navigator.pop(context);
                  showModalBottomSheet(
                    context: context,
                    builder: (ctx2) => SizedBox(
                      height: 160,
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.camera_alt),
                            title: const Text('Camera'),
                            onTap: () {
                              Navigator.pop(ctx2);
                              chatData.pickImage(context, true);
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.photo_library),
                            title: const Text('Gallery'),
                            onTap: () {
                              Navigator.pop(ctx2);
                              chatData.pickImage(context, false);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Clicked: ${option['label']}')));
                }
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.deepPurple.withOpacity(0.1),
                    radius: 25.0,
                    child: Icon(option['icon'] as IconData,
                        color: Colors.deepPurple, size: 25.0),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    option['label'] as String,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12.0),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

/// CHAT SCREEN
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chatData = Provider.of<ChatScreenData>(context, listen: false);

    return Container(
      color: Colors.white,
      child: SafeArea(

        child: Scaffold(
          backgroundColor: const Color(0xFFEBEBEB),
          appBar: ChatAppBar(
            friendName: chatData.chatFriendName,
            friendAvatarUrl: chatData.friendAvatarUrl,
          ),
          body: Column(
            children: [
              // CHAT MESSAGES START FROM TOP
              Expanded(
                child: Consumer<ChatScreenData>(
                  builder: (context, chatData, _) {
                    return ListView.builder(
                      reverse: false, // Start from top
                      padding: const EdgeInsets.all(8.0),
                      itemCount: chatData.messages.length,
                      itemBuilder: (context, index) {
                        final msg = chatData.messages[index];
                        return Align(
                          alignment:
                          msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4.0),
                            padding: const EdgeInsets.all(10.0),
                            decoration: BoxDecoration(
                              color: msg.isMe ? Colors.deepPurple : Colors.grey[300],
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: msg.isImage
                                ? Image.file(File(msg.content), width: 200)
                                : Text(
                              msg.content,
                              style: TextStyle(
                                  color: msg.isMe ? Colors.white : Colors.black),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              // MESSAGE INPUT
              MessageInputBar(
                userAvatarUrl: chatData.userAvatarUrl,
                onAttachmentPressed: () => showAttachmentSheet(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

