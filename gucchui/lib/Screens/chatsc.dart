import 'package:flutter/material.dart';
import 'package:provider/provider.dart';



/// Represents a single chat message with its content, time, and sender status.
class ChatMessage {
  final String message;
  final String time;
  final bool isSender;

  ChatMessage({
    required this.message,
    required this.time,
    required this.isSender,
  });
}

/// Manages the state of chat messages using ChangeNotifier.
class ChatData extends ChangeNotifier {
  final List<ChatMessage> _messages = <ChatMessage>[

  ];

  List<ChatMessage> get messages => _messages;

  /// Adds a new message to the chat list and notifies listeners.
  /// The time is set to "Just now" for new messages.
  void addMessage(String messageText, bool isSender) {
    if (messageText.trim().isEmpty) {
      return;
    }
    _messages.add(ChatMessage(
      message: messageText,
      time: 'Just now', // Simplified time for newly sent messages
      isSender: isSender,
    ));
    notifyListeners();
  }
}



class ChatarcScreen extends StatefulWidget {
  const ChatarcScreen({super.key});

  @override
  State<ChatarcScreen> createState() => _ChatarcScreenState();
}

class _ChatarcScreenState extends State<ChatarcScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Scrolls the chat list to the bottom.
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffF7F7FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            // No action for back button in this static UI
          },
        ),
        title: const Text(
          'Chat',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 15),

        child: Column(
          children: <Widget>[
            Expanded(
              child: Consumer<ChatData>(
                builder: (BuildContext context, ChatData chatData, Widget? child) {
                  // Schedule scroll to bottom after the new messages are rendered
                  // Only scroll if the widget is still mounted
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      _scrollToBottom();
                    }
                  });

                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    itemCount: chatData.messages.length,
                    itemBuilder: (BuildContext context, int index) {
                      final ChatMessage message = chatData.messages[index];
                      return Padding(
                        padding: EdgeInsets.only(top: index == 0 ? 0 : 10.0),
                        child: ChatMessageBubble(
                          message: message.message,
                          time: message.time,
                          isSender: message.isSender,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            MessageInputWidget(
              messageController: _messageController,
              onSendMessage: (String messageText) {
                // Use context.read to dispatch an action without rebuilding this widget
                Provider.of<ChatData>(context, listen: false).addMessage(messageText, true);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// A widget to display a single chat message bubble.
class ChatMessageBubble extends StatelessWidget {
  const ChatMessageBubble({
    super.key,
    required this.message,
    required this.time,
    required this.isSender,
  });

  final String message;
  final String time;
  final bool isSender;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isSender ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment:
        isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 10.0),
            decoration: BoxDecoration(
              color: isSender ? Color(0xffD0D5DD) : Color(0xffD0D5DD),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: isSender ? const Radius.circular(18) : const Radius.circular(4),
                bottomRight: isSender ? const Radius.circular(4) : const Radius.circular(18),
              ),
            ),
            child: Text(
              message,
              style: TextStyle(
                color: isSender ? Color(0xff475467) : Color(0xff475467),
                fontSize: 15.0,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: 4.0,
              left: isSender ? 0 : 8.0,
              right: isSender ? 8.0 : 0,
            ),
            child: Text(
              time,
              style: TextStyle(
                color: Colors.grey.shade500,
                fontSize: 12.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A widget for the message input field and send button.
class MessageInputWidget extends StatelessWidget {
  const MessageInputWidget({
    super.key,
    required this.messageController,
    required this.onSendMessage,
  });

  final TextEditingController messageController;
  final ValueChanged<String> onSendMessage;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,

      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 5,
                offset: const Offset(0, -3), // changes position of shadow
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(25.0),
                  ),
                  child: TextField(
                    controller: messageController,
                    decoration: const InputDecoration(
                      hintText: 'Type your message...',
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 10.0),
                    ),
                    onTapOutside: (PointerDownEvent event) {
                      FocusManager.instance.primaryFocus?.unfocus();
                    },
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.teal.shade400,
                ),
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: () {
                    final String messageText = messageController.text;
                    if (messageText.isNotEmpty) {
                      onSendMessage(messageText);
                      messageController.clear(); // Clear the input field
                    }
                  },
                ),
              ),
            ],
          ),

        ),
        const SizedBox(height: 50),

      ],
    );
  }
}