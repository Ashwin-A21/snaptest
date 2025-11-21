import 'package:flutter/material.dart';
import 'package:flutter_new_app/Screens/spalash%20screen.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';





class RelationshipCelebrationCard extends StatelessWidget {
  final String topText;
  final String ageText;
  final String names;
  final String imageUrl;

  const RelationshipCelebrationCard({
    super.key,
    required this.topText,
    required this.ageText,
    required this.names,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // like your PDF bg
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const RadialGradient(
              colors: [Colors.blue, Colors.deepPurple],
              center: Alignment.center,
              radius: 1.0,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Curved top text
              Text(
                topText,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 20),

              // Center image / avatars
              Image.asset(
                imageUrl,
                height: 160,
                fit: BoxFit.contain,
              ),

              const SizedBox(height: 20),

              // Age text
              Text(
                ageText,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 15),

              // Names inside tape-style container
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 3,
                      offset: const Offset(2, 2),
                    ),
                  ],
                ),
                child: Text(
                  names,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Share icon
              IconButton(
                onPressed: () {
                  // TODO: implement share logic
                },
                icon: const Icon(Icons.share, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
