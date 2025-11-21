import 'package:flutter/material.dart';
import 'contacts_screen.dart';

class VersionSelectionScreen extends StatelessWidget {
  const VersionSelectionScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        title: const Text('App Version Settings'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton(onPressed: null, child: const Text('V1')),
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('SELECT YOUR EXPERIENCE', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.deepPurple),
              title: const Text('Version 1', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('One'),
              onTap: () {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ContactSelectionScreen()));
              },
            ),
          ),
          const SizedBox(height: 10),
          ...List.generate(4, (i) => Opacity(
            opacity: 0.6,
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: const Icon(Icons.hourglass_bottom),
                title: Text('Version ${i+2}'),
                subtitle: const Text('Coming Soon'),
                onTap: null,
              ),
            ),
          )),
        ],
      ),
    );
  }
}
