import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_new_app/Screens/homepage.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_new_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ContactSelectionScreen extends StatefulWidget {
  const ContactSelectionScreen({super.key});

  @override
  State<ContactSelectionScreen> createState() =>
      _ContactSelectionScreenState();
}

class _ContactSelectionScreenState extends State<ContactSelectionScreen> {
  List<Contact>? _contacts;
  List<Contact>? _filteredContacts;
  bool _permissionDenied = false;

  // Selected contact (for those already using the app)
  Contact? _selectedContact;

  @override
  void initState() {
    super.initState();
    _fetchContacts();
  }

  Future<void> _fetchContacts() async {

    if (!await FlutterContacts.requestPermission(readonly: true)) {
      setState(() => _permissionDenied = true);
      return;
    }

    final contacts = await FlutterContacts.getContacts(
      withProperties: true,
      withPhoto: true,
    );

    setState(() {
      _contacts = contacts;
      _filteredContacts = contacts;
    });

  }



  void _filterContacts(String query) {
    setState(() {
      _filteredContacts = _contacts
          ?.where((c) =>
          c.displayName.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  bool contactIsInApp(Contact contact) {

    final name = contact.displayName.toLowerCase();
    return name.contains('akhil') || name.contains('abhi');
  }

  Future<void> _inviteContact(Contact contact) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final inviterId = prefs.getString('user_id') ?? '';
      await prefs.setString('friend_name', contact.displayName);
      final url = 'https://play.google.com/store/apps/details?id=com.gucchui';
      final message = "Hey ${contact.displayName} 👋,\nJoin me on Gucchui 🚀\nInstall the app 👉 $url\nMy code: $inviterId";
      Share.share(message, subject: "You're invited!");
    } catch (e) {
      Share.share("Join me 👉 https://play.google.com/store/apps/details?id=com.gucchui", subject: "You're invited!");
    }
  }

  void _sendInvitationAndNavigate() {
    if (_selectedContact != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
          Text('Invitation sent to ${_selectedContact!.displayName}'),
        ),
      );
      // Navigate to Home screen (replace with your route)
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a friend to invite'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_permissionDenied) {
      return const Scaffold(
        body: Center(child: Text('Permission denied')),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Select friends',
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _contacts == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Selected contact display + search
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(25)),
              child: Row(
                children: [
                  Text(
                    'Add : ${_selectedContact?.displayName ?? ''}',
                    style: const TextStyle(
                        color: Colors.purple,
                        fontSize: 16,
                        fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      onChanged: _filterContacts,
                      decoration: const InputDecoration(
                        hintText: 'Search...',
                        border: InputBorder.none,
                        contentPadding:
                        EdgeInsets.symmetric(horizontal: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Contact list
          Expanded(
            child: (_filteredContacts == null || _filteredContacts!.isEmpty)
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('No contacts found'),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () async {
                            final prefs = await SharedPreferences.getInstance();
                            final inviterId = prefs.getString('user_id') ?? '';
                            final url = 'https://play.google.com/store/apps/details?id=com.gucchui';
                            final message = 'Join me on Gucchui. Install: ' + url + ' My code: ' + inviterId;
                            Share.share(message, subject: 'Invite');
                          },
                          child: const Text('Invite friends'),
                        )
                      ],
                    ),
                  )
                : ListView.builder(
              itemCount: _filteredContacts?.length ?? 0,
              itemBuilder: (context, index) {
                final contact = _filteredContacts![index];
                final displayName = contact.displayName;
                final photo = contact.photo;
                final inApp = contactIsInApp(contact);

                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage:
                    photo != null ? MemoryImage(photo) : null,
                    backgroundColor: Colors.grey.shade300,
                    radius: 26,
                    child: photo == null
                        ? const Icon(Icons.person, color: Colors.white)
                        : null,
                  ),
                  title: Text(displayName,
                      style:
                      const TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: Text(displayName
                      .toLowerCase()
                      .replaceAll(' ', '_')),
                  trailing: inApp
                      ? Radio<Contact>(
                    value: contact,
                    groupValue: _selectedContact,
                    activeColor: Colors.purple,
                    onChanged: (Contact? value) {
                      setState(() {
                        _selectedContact = value;
                      });
                    },
                  )
                      : TextButton(
                    onPressed: () => _inviteContact(contact),
                    child: const Text(
                      'Invite',
                      style: TextStyle(
                          color: Colors.purple,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                );
              },
            ),
          ),
          // Send Invitation button (for selected in-app contact)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 16),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              onPressed: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>  HomePage(), // Replace with your HomeScreen widget
                  ),
                );
                },
              child: const Text(
                'Send Invitation',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          ),
          SizedBox(height: 35,),
        ],
      ),
    );
  }
}
