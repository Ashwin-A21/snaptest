import 'package:flutter/material.dart';


class StickerGridScreen extends StatelessWidget {
  final List<Map<String, String>> stickers = [
    {'image': 'https://i.imgur.com/0Z4Dg3X.png', 'label': 'BESTIES'},
    {'image': 'https://i.imgur.com/DHb1ahj.png', 'label': 'FRIENDS FOREVER'},
    {'image': 'https://i.imgur.com/YjYzJP3.png', 'label': 'DEVILS'},
    {'image': 'https://i.imgur.com/3aYXs6K.png', 'label': 'OUR SQUAD'},
    {'image': 'https://i.imgur.com/muQjxDk.png', 'label': 'UDAY ABHI'},
    {'image': 'https://i.imgur.com/kNL3HwG.png', 'label': 'BEST FRIENDS'},
    {'image': 'https://i.imgur.com/3RA7OlB.png', 'label': 'US'},
    {'image': 'https://i.imgur.com/vUeTVvG.png', 'label': 'WE'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        centerTitle: true,
        title: Text('Version 1'),
      ),
      body: Container(
        color: Colors.white,
        padding: EdgeInsets.all(8),
        child: GridView.builder(
          itemCount: stickers.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemBuilder: (context, index) {
            final sticker = stickers[index];
            return GestureDetector(
              onTap: () => _showStickerPopup(context, sticker),
              child: Image.network(sticker['image']!, fit: BoxFit.contain),
            );
          },
        ),
      ),
    );
  }

  void _showStickerPopup(BuildContext context, Map<String, String> sticker) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) {
        return Dialog(
          elevation: 0,
          backgroundColor: Colors.grey[100],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.network(sticker['image']!, height: 180),
                SizedBox(height: 20),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.black, Colors.purple],
                    ),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    sticker['label']!,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
