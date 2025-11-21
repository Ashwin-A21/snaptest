import 'package:flutter/material.dart';

class Atcard extends StatefulWidget {
  const Atcard({super.key});

  @override
  State<Atcard> createState() => _AtcardState();
}

class _AtcardState extends State<Atcard> {
  void _showProfileCard(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // makes it taller if needed
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min, // fit content
            children: [
              // Profile circle
              const CircleAvatar(
                radius: 40,
                backgroundImage: AssetImage(
                  "assets/images/snicker.jpg",
                ),
              ),
              const SizedBox(height: 16),

              // Username section
              const Text(
                "@",
                style: TextStyle(fontSize: 20, color: Colors.deepPurple),
              ),
              const SizedBox(height: 6),
              const Text(
                "Username",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black),
              ),

              const SizedBox(height: 20),

              // Username handle styled button
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.deepPurple,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text(
                      "@uday_chetan_",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.copy, color: Colors.white, size: 18),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Mobile field
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    "Mobile: ",
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.bold),
                  ),
                  Text("99######", style: TextStyle(fontSize: 16)),
                  SizedBox(width: 6),
                  Icon(Icons.copy, size: 16),
                ],
              ),

              const SizedBox(height: 12),

              // Email field
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    "Email: ",
                    style: TextStyle(
                        fontSize: 16,
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.bold),
                  ),
                  Text("example@gmail.com", style: TextStyle(fontSize: 16)),
                  SizedBox(width: 6),
                  Icon(Icons.copy, size: 16),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => _showProfileCard(context),
            child: const Text("Show Profile Card"),
          ),
        ),
      ),
    );
  }
}
