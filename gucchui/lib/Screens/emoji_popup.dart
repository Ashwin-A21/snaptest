// import 'package:flutter/material.dart';
// import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
//
// class EmojiPopup extends StatelessWidget {
//   final Function(String emoji) onEmojiSelected;
//
//   const EmojiPopup({super.key, required this.onEmojiSelected});
//
//   @override
//   Widget build(BuildContext context) {
//     return Positioned(
//       right: 10,
//       bottom: 70,
//       child: Material(
//         elevation: 4,
//         borderRadius: BorderRadius.circular(12),
//         child: SizedBox(
//           height: 250,
//           width: 300,
//           child: EmojiPicker(
//             onEmojiSelected: (category, emoji) {
//               onEmojiSelected(emoji.emoji);
//               Navigator.pop(context);
//             },
//             config: const Config(
//               columns: 6,
//               emojiSizeMax: 32,
//               bgColor: Colors.white,
//               indicatorColor: Colors.blue,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
