import 'package:flutter/material.dart';

class MojiPopup extends StatelessWidget {
  final Function(String moji) onMojiSelected;

  const MojiPopup({super.key, required this.onMojiSelected});

  @override
  Widget build(BuildContext context) {
    final mojis = ['🔥', '😂', '😎', '❤️', '🤔', '🙌', '👑', '💥'];

    return Positioned(
      right: 10,
      bottom: 330,
      child: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 150,
          width: 180,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: GridView.builder(
            itemCount: mojis.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              final moji = mojis[index];
              return GestureDetector(
                onTap: () {
                  onMojiSelected(moji);
                  Navigator.pop(context);
                },
                child: Center(
                  child: Text(moji, style: const TextStyle(fontSize: 24)),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
