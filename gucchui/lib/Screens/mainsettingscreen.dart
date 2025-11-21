import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// User profile data
class UserProfileData extends ChangeNotifier {
  String name;
  String username;
  String phoneNumber;
  String email;
  String birthday;
  String verificationId;

  UserProfileData({
    required this.name,
    required this.username,
    required this.phoneNumber,
    required this.email,
    required this.birthday,
    required this.verificationId,
  });
}

/// Profile navigation option
class ProfileOption {
  final IconData icon;
  final String title;
  final Widget screen;

  ProfileOption({
    required this.icon,
    required this.title,
    required this.screen,
  });
}

/// List of profile options
final List<ProfileOption> profileOptions = [
  ProfileOption(icon: Icons.info_outline, title: 'Personal Info', screen: const PersonalInfoScreen()),
  ProfileOption(icon: Icons.lock_outline, title: 'Password & Security', screen: const PasswordSecurityScreen()),
  ProfileOption(icon: Icons.psychology_outlined, title: 'How atman works', screen: const HowAtmanWorksScreen()),
  ProfileOption(icon: Icons.thumb_up_alt_outlined, title: 'Support & Feedback', screen: const SupportFeedbackScreen()),
  ProfileOption(icon: Icons.favorite, title: 'Support Venma', screen: const SupportVenmaScreen()),
];

/// Profile option tile
class ProfileOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ProfileOptionTile({
    required this.icon,
    required this.title,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 24, color: Colors.black87),
              const SizedBox(width: 16),
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87)),
              ),
              const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

/// Key-Value display widget
class KeyValueDisplay extends StatelessWidget {
  final String keyText;
  final String valueText;
  final TextStyle? keyStyle;
  final TextStyle? valueStyle;

  const KeyValueDisplay({
    required this.keyText,
    required this.valueText,
    this.keyStyle,
    this.valueStyle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(keyText, style: keyStyle ?? const TextStyle(fontSize: 16, color: Colors.black87)),
          Text(valueText, style: valueStyle ?? const TextStyle(fontSize: 16, color: Colors.black54)),
        ],
      ),
    );
  }
}

/// Profile overview screen
class ProfileOverviewScreen extends StatelessWidget {
  const ProfileOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProfile = Provider.of<UserProfileData>(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Profile', style: TextStyle(color: Colors.purple)),
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 24),
          KeyValueDisplay(keyText: 'Name', valueText: userProfile.name, keyStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500), valueStyle: const TextStyle(fontSize: 18, color: Colors.black54)),
          KeyValueDisplay(keyText: 'Username', valueText: userProfile.username, keyStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500), valueStyle: const TextStyle(fontSize: 18, color: Colors.black54)),
          const SizedBox(height: 24),
          const Divider(height: 1, color: Colors.grey),
          const SizedBox(height: 16),
          ...profileOptions.map((option) => ProfileOptionTile(
            icon: option.icon,
            title: option.title,
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => option.screen));
            },
          )),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Personal Info Screen
class PersonalInfoScreen extends StatelessWidget {
  const PersonalInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProfile = Provider.of<UserProfileData>(context);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Personal Info', style: TextStyle(color: Colors.purple)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          KeyValueDisplay(keyText: 'Phone', valueText: userProfile.phoneNumber),
          KeyValueDisplay(keyText: 'Email', valueText: userProfile.email),
          KeyValueDisplay(keyText: 'Birthday', valueText: userProfile.birthday),
          KeyValueDisplay(keyText: 'Verification ID', valueText: userProfile.verificationId),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Password & Security Screen
class PasswordSecurityScreen extends StatelessWidget {
  const PasswordSecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Password & Security', style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logout functionality not implemented.')),
                );
              },
              child: Center(child: const Text('Logout', style: TextStyle(fontSize: 16, color: Colors.red))),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// How Atman Works Screen
class HowAtmanWorksScreen extends StatelessWidget {
  const HowAtmanWorksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('How atman works', style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Information about how "atman" works will be displayed here.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.black54),
          ),
        ),
      ),
    );
  }
}

/// Support & Feedback Screen
class SupportFeedbackScreen extends StatelessWidget {
  const SupportFeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Support & Feedback', style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: ListView(
        children: const [
          SizedBox(height: 16),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Text('Feedback and support details go here.'),
          ),
        ],
      ),
    );
  }
}

/// Support Venma Screen
class SupportVenmaScreen extends StatelessWidget {
  const SupportVenmaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Support Venma', style: TextStyle(color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Thank you for supporting Venma! Details about how you can support will be here.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.black54),
          ),
        ),
      ),
    );
  }
}


