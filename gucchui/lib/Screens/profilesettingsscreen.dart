import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


import 'dart:async';
// import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';

/// DATA_MODEL
/// Represents the user's profile information.
class UserProfile with ChangeNotifier {
  String _name;
  String _profileImageAsset;
  String _avatarImageAsset;

  UserProfile({
    required String name,
    required String profileImageAsset,
    required String avatarImageAsset,
  }) : _name = name,
       _profileImageAsset = profileImageAsset,
       _avatarImageAsset = avatarImageAsset;

  String get name => _name;
  String get profileImageAsset => _profileImageAsset;
  String get avatarImageAsset => _avatarImageAsset;

  // Example of a method to update state
  void updateName(String newName) {
    if (_name != newName) {
      _name = newName;
      notifyListeners();
    }
  }
}

/// Represents the various settings data available in the application.
class SettingsData with ChangeNotifier {
  String _removeFriendText;
  String _chatSettingTitle;
  List<String> _chatSubSettings;
  String _statusTitle;
  List<String> _statusSubSettings;

  SettingsData({
    required String removeFriendText,
    required String chatSettingTitle,
    required List<String> chatSubSettings,
    required String statusTitle,
    required List<String> statusSubSettings,
  }) : _removeFriendText = removeFriendText,
       _chatSettingTitle = chatSettingTitle,
       _chatSubSettings = chatSubSettings,
       _statusTitle = statusTitle,
       _statusSubSettings = statusSubSettings;

  String get removeFriendText => _removeFriendText;
  String get chatSettingTitle => _chatSettingTitle;
  List<String> get chatSubSettings => _chatSubSettings;
  List<String> get statusSubSettings => _statusSubSettings;
  String get statusTitle => _statusTitle;

  // Example of a method to update state
  void updateChatSettingTitle(String newTitle) {
    if (_chatSettingTitle != newTitle) {
      _chatSettingTitle = newTitle;
      notifyListeners();
    }
  }
}

/// A custom widget for a menu item in the profile screen or bottom sheet.
class _ProfileMenuItem extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final IconData? leadingIcon;
  final Widget? trailing;

  const _ProfileMenuItem({
    required this.text,
    required this.onTap,
    this.leadingIcon,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: ListTile(
        leading: leadingIcon != null
            ? Icon(leadingIcon, color: Colors.grey[700])
            : null,
        title: Text(text, style: const TextStyle(fontSize: 18.0)),
        trailing: trailing ?? const Icon(Icons.keyboard_arrow_right),
        onTap: onTap,
      ),
    );
  }
}

/// A custom widget for a settings section item.
class _SettingsSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final Widget? trailing;

  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: ListTile(
        leading: Icon(icon, color: Colors.grey[700]),
        title: Text(title, style: const TextStyle(fontSize: 16.0)),
        trailing: trailing ?? const Icon(Icons.keyboard_arrow_right),
        onTap: onTap,
        tileColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      ),
    );
  }
}

/// The main profile screen displaying user information and navigation to settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {





  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0, // Hide the app bar visually but keep system padding
        elevation: 0,
      ),
      body: Consumer<UserProfile>(
        builder: (BuildContext context, UserProfile userProfile, Widget? child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const SizedBox(height: 24.0),
              Center(
                child: Text(
                  userProfile.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16.0),
              Center(
                child: CircleAvatar(
                  radius: 50,
                  backgroundImage: AssetImage(userProfile.profileImageAsset),
                ),
              ),
              const SizedBox(height: 24.0),
              Padding(
                padding: const EdgeInsets.only(left: 55),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("@Uday_chetan_",style: TextStyle(color: Colors.black,fontSize:20,fontWeight: FontWeight.bold),),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: <Widget>[
                  IconButton(
                    icon: const Icon(Icons.alternate_email),
                    onPressed: () => _showProfileCard(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.star),

                    onPressed: () => _showSTARProfileCard(context),
                  ),
                  IconButton(
                    icon: const Icon(Icons.info_outline),
                    onPressed: () => _showSTProfileCard(context),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.red, width: 2),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.more_horiz),
                      onPressed: () {
                        showModalBottomSheet<void>(
                          context: context,
                          builder: (BuildContext bc) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 24.0),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  _ProfileMenuItem(
                                    text: 'Version 1 settings',
                                    leadingIcon: Icons.settings,
                                    onTap: () {
                                      Navigator.pop(bc); // Dismiss
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute<void>(
                                          builder: (BuildContext context) =>
                                              const SettingsScreen(),
                                        ),
                                      );
                                    },
                                  ),
                                  _ProfileMenuItem(
                                    text: 'Share',
                                    leadingIcon: Icons.share,
                                    onTap: () {
                                      Navigator.pop(bc);
                                      // Implement share functionality
                                    },
                                  ),
                                  _ProfileMenuItem(
                                    text: 'Edit Version 1 Myprofile',
                                    leadingIcon: Icons.edit,
                                    onTap: () {
                                      Navigator.pop(bc);
                                      // Implement edit profile functionality
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24.0),
              Expanded(
                child: Stack(
                  children: [
                    // The image fills available space
                    Positioned.fill(
                      child: Image.asset(
                        userProfile.avatarImageAsset,
                        fit: BoxFit.cover,
                      ),
                    ),

                    // Gradient overlay (optional for better button visibility)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.center,
                            colors: [
                              Colors.black.withOpacity(0.6),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Two buttons at the bottom, centered horizontally
                    Align(
                    alignment: Alignment.center,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 410.0),
                        child: Column(

                          children: [
                            ElevatedButton.icon(
                              onPressed: () {

                              },
                              icon: const Icon(Icons.edit),
                              label: const Text("Edit mymoji"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white.withOpacity(0.9),
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 44, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22),
                                ),
                              ),
                            ),
                            SizedBox(height: 15,),
                            ElevatedButton.icon(
                              onPressed: () {

                              },

                              label: const Text("40 atoman"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 54, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(22),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16.0),
            ],
          );
        },
      ),
    );
  }
}

void _showProfileCard(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true, // makes it taller if needed
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (ctx) {
      return Container(
        height: 400, // Fixed height for bottom sheet
        width: MediaQuery.of(context).size.width * 0.9, // 90% of screen width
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
                "assets/images/snicker.jpg", // demo profile image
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
                color: Colors.black,
              ),
            ),

            const SizedBox(height: 20),

            // Username handle styled button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
                    fontWeight: FontWeight.bold,
                  ),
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
                    fontWeight: FontWeight.bold,
                  ),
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

void _showSTProfileCard(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true, // makes it taller if needed
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (ctx) {
      return Container(
        height: 350, // Fixed height for bottom sheet
        width: MediaQuery.of(context).size.width * 0.9, // 90% of screen width
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.info_outline, size: 40, color: Colors.purple),
              const SizedBox(height: 8),

              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple, // Purple background
                  foregroundColor: Colors.white,  // White text
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20), // Radius 20
                  ),
                ),
                child: const Text("1M 18 DAYS"),
              )

            ],
          ),
        ),
      );
    },
  );
}

void _showSTARProfileCard(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true, // makes it taller if needed
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
    ),
    builder: (ctx) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.star, size: 40, color: Colors.purple),
            SizedBox(height: 8),
            Text(
              "Venma ID",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.purple,
              ),
            ),
            SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Venma ID\nVersion 3 (coming soon)",
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
            ),
            SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Secret Name\nVersion 4 (coming soon)",
                style: TextStyle(fontSize: 16, color: Colors.black),
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      );
    },
  );
}

/// The settings screen displaying various options.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {

  File? _pickedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Pick from Gallery'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final picked = await _picker.pickImage(source: ImageSource.gallery);
                  if (picked != null) {
                    setState(() => _pickedImage = File(picked.path));
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take a Photo'),
                onTap: () async {
                  Navigator.pop(ctx);
                  final picked = await _picker.pickImage(source: ImageSource.camera);
                  if (picked != null) {
                    setState(() => _pickedImage = File(picked.path));
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Version 1 - Setting in my profile'),
        leading: const BackButton(),
      ),
      body: Consumer2<UserProfile, SettingsData>(
        builder:
            (
              BuildContext context,
              UserProfile userProfile,
              SettingsData settingsData,
              Widget? child,
            ) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const SizedBox(height: 24.0),
                Center(
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 50,
                      backgroundImage: _pickedImage != null
                          ? FileImage(_pickedImage!)
                          : const AssetImage("assets/images/snicker.jpg") as ImageProvider,
                    ),
                  ),
                ),
                  const SizedBox(height: 8.0),
                  Center(
                    child: Text(
                      'Edit profile photo',
                      style: TextStyle(color: Colors.blueAccent[700]),
                    ),
                  ),
                  const SizedBox(height: 24.0),
                  _SettingsSection(
                    title: settingsData.removeFriendText,
                    icon: Icons.person_remove_alt_1,
                    onTap: () {},
                  ),
                  const SizedBox(height: 8.0),
                  _SettingsSection(
                    title: settingsData.chatSettingTitle,
                    icon: Icons.chat_bubble_outline,
                    onTap: () {},
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 64.0,
                      right: 16.0,
                      top: 8.0,
                      bottom: 16.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: settingsData.chatSubSettings
                          .map<Widget>(
                            (String setting) => Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4.0,
                              ),
                              child: Text(
                                setting,
                                style: const TextStyle(fontSize: 14.0),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  _SettingsSection(
                    title: settingsData.statusTitle,
                    icon: Icons.info_outline,
                    onTap: () {},
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 64.0,
                      right: 16.0,
                      top: 8.0,
                      bottom: 16.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: settingsData.statusSubSettings
                          .map<Widget>(
                            (String setting) => Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4.0,
                              ),
                              child: Text(
                                setting,
                                style: const TextStyle(fontSize: 14.0),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              );
            },
      ),
    );
  }
}
