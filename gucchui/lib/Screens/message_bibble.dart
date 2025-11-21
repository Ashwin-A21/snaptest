// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../models/message_model.dart'; // Adjust path as needed
//
// class SnapMessageBubble extends StatelessWidget {
//   final MessageModel message;
//   final VoidCallback? onTapMedia; // Callback when a media message is tapped
//   final bool showSenderAvatar; // To show avatar for first message in a block from receiver
//
//   const SnapMessageBubble({
//     Key? key,
//     required this.message,
//     this.onTapMedia,
//     this.showSenderAvatar = false,
//   }) : super(key: key);
//
//   Color _getBubbleColor(BuildContext context) {
//     final bool isMedia = message.isMedia;
//     // Check if the current user (receiver of the message) has opened it
//     final bool mediaOpenedByCurrentUser = message.isMediaOpened && !message.isSender;
//     // Check if the recipient (if current user is sender) has opened it
//     final bool mediaOpenedByRecipient = message.isOpenedByRecipient && message.isSender;
//
//     if (message.isSender) {
//       if (isMedia && !mediaOpenedByRecipient) return Colors.redAccent.shade200; // Unopened Snap/Image sent
//       if (isMedia && mediaOpenedByRecipient) return Colors.blueGrey[200]!; // Opened Snap/Image sent
//       return Colors.blue[300]!; // Sent text chat
//     } else { // Received message
//       if (isMedia && !mediaOpenedByCurrentUser) return Colors.purpleAccent.shade200; // Unopened Snap/Image received
//       if (isMedia && mediaOpenedByCurrentUser) return Colors.blueGrey[200]!; // Opened Snap/Image received by me
//       return Colors.grey[300]!; // Received text chat
//     }
//   }
//
//   Widget _buildMessageContent(BuildContext context) {
//     bool isMedia = message.isMedia;
//     // For received messages: has the current user opened it?
//     bool mediaOpenedByCurrentUser = message.isMediaOpened && !message.isSender;
//     // For sent messages: has the recipient opened it?
//     bool mediaOpenedByRecipient = message.isOpenedByRecipient && message.isSender;
//
//     bool canTapToOpen = isMedia && !message.isSender && !mediaOpenedByCurrentUser; // Only tappable if it's media, received, and not yet opened by me
//
//     Widget contentChild;
//     TextStyle textStyle;
//
//     if (message.isSender) {
//       textStyle = TextStyle(color: (isMedia && !mediaOpenedByRecipient) ? Colors.white : Colors.black87);
//     } else { // Received message
//       textStyle = TextStyle(color: (isMedia && !mediaOpenedByCurrentUser) ? Colors.white : Colors.black87);
//     }
//     if ((isMedia && mediaOpenedByCurrentUser) || (isMedia && mediaOpenedByRecipient)) {
//       textStyle = TextStyle(color: Colors.grey[700], fontStyle: FontStyle.italic);
//     }
//
//
//     if (canTapToOpen) {
//       contentChild = Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(
//             message.type == 'snap_placeholder' ? Icons.square_outlined : Icons.image_outlined, // Snapchat uses filled square for unread
//             color: textStyle.color,
//             size: 18,
//           ),
//           const SizedBox(width: 8),
//           Text(message.content, style: textStyle.copyWith(fontWeight: FontWeight.w500)),
//         ],
//       );
//     } else if (isMedia && (mediaOpenedByCurrentUser || mediaOpenedByRecipient)) {
//       String openedText = "Opened"; // Default
//       if (message.isSender && mediaOpenedByRecipient) openedText = "Opened by recipient";
//       if (!message.isSender && mediaOpenedByCurrentUser) openedText = "You opened this";
//
//       contentChild = Text(
//         // "${message.type == 'snap_placeholder' ? "Snap" : "Image"} Viewed",
//         openedText,
//         style: textStyle,
//       );
//     } else { // Regular text or already opened media (sender's view of own media)
//       contentChild = Text(message.content, style: textStyle);
//     }
//
//     return InkWell(
//       onTap: (isMedia && !message.isSender && !message.isMediaOpened && onTapMedia != null) ? onTapMedia : null, // Only allow tap for unread received media
//       splashColor: Colors.transparent,
//       highlightColor: Colors.transparent,
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
//         child: contentChild,
//       ),
//     );
//   }
//
//   Widget _buildStatusIndicator(BuildContext context) {
//     if (!message.isSender) return const SizedBox.shrink(); // No status for received messages here
//
//     IconData iconData;
//     Color iconColor = Colors.grey[600]!;
//     double iconSize = 14.0;
//
//     switch (message.status) {
//       case MessageStatus.sending:
//         return SizedBox(width: iconSize, height: iconSize, child: CircularProgressIndicator(strokeWidth: 1.5, color: iconColor,));
//       case MessageStatus.sent:
//         iconData = Icons.check_circle_outline_rounded; // Or Snapchat's arrow
//         break;
//       case MessageStatus.delivered:
//         iconData = Icons.check_circle_rounded; // Or Snapchat's filled arrow
//         break;
//       case MessageStatus.read: // For text messages read by recipient
//         if (message.isMedia && message.isOpenedByRecipient) {
//           return Text("Opened", style: TextStyle(fontSize: 10, color: iconColor));
//         } else if (message.isMedia) { // Media sent but not yet opened by recipient
//           iconData = Icons.send_outlined; // Or arrow indicating sent, not yet opened
//           iconColor = Colors.redAccent.shade100;
//         } else { // Text message read
//           iconData = Icons.done_all_rounded; // Or different "Read" indicator
//           iconColor = Theme.of(context).primaryColor;
//         }
//         break;
//       case MessageStatus.failed:
//         iconData = Icons.error_outline_rounded;
//         iconColor = Colors.red;
//         break;
//       default:
//         return const SizedBox.shrink();
//     }
//     return Icon(iconData, size: iconSize, color: iconColor);
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isSender = message.isSender;
//     final mediaQuery = MediaQuery.of(context);
//     final isMedia = message.isMedia;
//
//     // Snapchat-like bubble shape (more squared)
//     final BorderRadius bubbleRadius = BorderRadius.circular(18);
//
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 2.5, horizontal: 8.0),
//       child: Row(
//         mainAxisAlignment: isSender ? MainAxisAlignment.end : MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.end, // Align status icon/avatar with bottom
//         children: [
//           if (!isSender && showSenderAvatar) ...[
//             CircleAvatar(
//               radius: 14,
//               backgroundColor: Colors.grey[300], // Placeholder
//               // child: Text("U"), // Placeholder initial
//             ),
//             const SizedBox(width: 6),
//           ],
//           // If not showing avatar, add space to align with messages that do
//           if (!isSender && !showSenderAvatar) const SizedBox(width: 34),
//
//
//           Column(
//             crossAxisAlignment: isSender ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//             children: [
//               Container(
//                 constraints: BoxConstraints(maxWidth: mediaQuery.size.width * 0.7),
//                 decoration: BoxDecoration(
//                   color: _getBubbleColor(context),
//                   borderRadius: bubbleRadius,
//                 ),
//                 child: _buildMessageContent(context),
//               ),
//               if (message.isSender || (!message.isSender && message.isMedia && message.isMediaOpened)) // Show time/status for sender, or for opened received media
//                 Padding(
//                   padding: const EdgeInsets.only(top: 2.0, right: 5.0, left: 5.0),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       if (isSender) ...[
//                         _buildStatusIndicator(context),
//                         const SizedBox(width: 4),
//                       ],
//                       Text(
//                         DateFormat('h:mm a').format(message.timestamp), // Requires intl package
//                         style: TextStyle(fontSize: 10, color: Colors.grey[600]),
//                       ),
//                     ],
//                   ),
//                 ),
//             ],
//           ),
//           // Status icon for sender, moved under the bubble for Snapchat style
//           // if (isSender) ...[
//           //   const SizedBox(width: 6),
//           //   _buildStatusIndicator(context),
//           // ],
//         ],
//       ),
//     );
//   }
// }
