import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_new_app/Screens/version_selection_screen.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_new_app/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'login_screen.dart';
// Consider adding a package for OTP input:
// import 'package:pinput/pinput.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _selectedGender; // For Dropdown
  final _usernameController = TextEditingController();
  final _otpController = TextEditingController(); // Or use Pinput controller
  final _referralController = TextEditingController();

  bool _otpSent = false;
  bool _isRegisterButtonEnabled = false; // Controls the enabled state of the register button
  bool _isSendingOtp = false;
  bool _isRegistering = false; // For main registration loading state
  int _secondsRemaining = 0;
  Timer? _timer;
  late final String _apiBase;
  String? _verificationId;

  // --- OTP Timer Logic ---
  void _startOtpTimer() {
    _secondsRemaining = 30; // Or make this configurable
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) { // Check if widget is still mounted
        timer.cancel();
        return;
      }
      if (_secondsRemaining == 0) {
        timer.cancel();
        setState(() {}); // Update UI to enable resend
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  // --- Send OTP Logic ---
  @override
  void initState() {
    super.initState();
    () async {
      await Realtime.ensureBase();
      setState(() {
        _apiBase = Realtime.baseUrl;
      });
    }();
  }

  void _sendOtp() async {
    final raw = _phoneController.text.trim();
    if (raw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter phone number')));
      return;
    }
    String phone = raw;
    if (!phone.startsWith('+')) {
      if (phone.length == 10) {
        phone = '+91$phone';
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter E.164 phone (e.g., +911234567890)')));
        return;
      }
    }
    setState(() {
      _otpSent = true;
      _isSendingOtp = true;
      _isRegisterButtonEnabled = false;
      _otpController.clear();
    });
    _startOtpTimer();
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phone,
      verificationCompleted: (credential) async {
        try {
          final userCred = await FirebaseAuth.instance.signInWithCredential(credential);
          final uid = userCred.user?.uid ?? '';
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_id', uid);
          await prefs.setString('phone', phone);
          await Realtime.connect(uid);
          if (!mounted) return;
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const VersionSelectionScreen()));
        } catch (_) {}
      },
      verificationFailed: (e) {
        if (!mounted) return;
        setState(() => _isSendingOtp = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? 'Verification failed')));
      },
      codeSent: (verificationId, resendToken) async {
        if (!mounted) return;
        setState(() {
          _verificationId = verificationId;
          _isSendingOtp = false;
          _isRegisterButtonEnabled = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('OTP sent')));
      },
      codeAutoRetrievalTimeout: (verificationId) {
        _verificationId = verificationId;
      },
    );
  }

  // --- Register Logic ---
  void _register() async {
    if (!_formKey.currentState!.validate()) {
      return; // Validation failed
    }
    // Additional check for gender if using dropdown
    if (_selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select your gender.")),
      );
      return;
    }

    // Ensure OTP is entered and validated if _otpSent is true
    if (_otpSent && _otpController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter the 6-digit OTP.")),
      );
      return;
    }


    setState(() => _isRegistering = true);

    try {
      if (_verificationId == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Send OTP first')));
        return;
      }
      final credential = PhoneAuthProvider.credential(verificationId: _verificationId!, smsCode: _otpController.text.trim());
      final userCred = await FirebaseAuth.instance.signInWithCredential(credential);
      final uid = userCred.user?.uid ?? '';
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', uid);
      await prefs.setString('phone', _phoneController.text.trim());
      await prefs.setString('username', _usernameController.text.trim());
      await prefs.setString('name', _nameController.text.trim());
      final referral = _referralController.text.trim();
      try {
        final token = await FirebaseMessaging.instance.getToken();
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'name': _nameController.text.trim(),
          'username': _usernameController.text.trim(),
          'gender': _selectedGender,
          'phone': _phoneController.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
          if (token != null) 'fcmToken': token,
        }, SetOptions(merge: true));
      } catch (_) {}
      if (referral.isNotEmpty) {
        try {
          await FirebaseFirestore.instance.collection('friendships').doc(uid).set({'friends': FieldValue.arrayUnion([referral])}, SetOptions(merge: true));
          await FirebaseFirestore.instance.collection('friendships').doc(referral).set({'friends': FieldValue.arrayUnion([uid])}, SetOptions(merge: true));
          await prefs.setString('friend_id', referral);
        } catch (_) {}
      }
      await Realtime.connect(uid);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const VersionSelectionScreen()), (route) => false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registration failed: $e')));
    } finally {
      if (mounted) {
        setState(() => _isRegistering = false);
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isRegistering = true);
    try {
      final userCred = await FirebaseAuth.instance.signInWithProvider(GoogleAuthProvider());
      final uid = userCred.user?.uid ?? '';
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', uid);
      await prefs.setString('email', userCred.user?.email ?? '');
      await prefs.setString('name', userCred.user?.displayName ?? '');
      final referral = _referralController.text.trim();
      try {
        final token = await FirebaseMessaging.instance.getToken();
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'name': userCred.user?.displayName ?? '',
          'email': userCred.user?.email ?? '',
          'photoURL': userCred.user?.photoURL ?? '',
          'provider': 'google',
          'createdAt': FieldValue.serverTimestamp(),
          if (token != null) 'fcmToken': token,
        }, SetOptions(merge: true));
      } catch (_) {}
      if (referral.isNotEmpty) {
        try {
          await FirebaseFirestore.instance.collection('friendships').doc(uid).set({'friends': FieldValue.arrayUnion([referral])}, SetOptions(merge: true));
          await FirebaseFirestore.instance.collection('friendships').doc(referral).set({'friends': FieldValue.arrayUnion([uid])}, SetOptions(merge: true));
          await prefs.setString('friend_id', referral);
        } catch (_) {}
      }
      await Realtime.connect(uid);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const VersionSelectionScreen()), (route) => false);
    } catch (e) {
      try {
        final gUser = await GoogleSignIn().signIn();
        if (gUser == null) {
          setState(() => _isRegistering = false);
          return;
        }
        final gAuth = await gUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: gAuth.accessToken,
          idToken: gAuth.idToken,
        );
        final userCred = await FirebaseAuth.instance.signInWithCredential(credential);
        final uid = userCred.user?.uid ?? '';
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_id', uid);
        await prefs.setString('email', userCred.user?.email ?? '');
        await prefs.setString('name', userCred.user?.displayName ?? '');
        try {
          final token = await FirebaseMessaging.instance.getToken();
          await FirebaseFirestore.instance.collection('users').doc(uid).set({
            'name': userCred.user?.displayName ?? '',
            'email': userCred.user?.email ?? '',
            'photoURL': userCred.user?.photoURL ?? '',
            'provider': 'google',
            'createdAt': FieldValue.serverTimestamp(),
            if (token != null) 'fcmToken': token,
          }, SetOptions(merge: true));
        } catch (_) {}
        await Realtime.connect(uid);
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => const VersionSelectionScreen()), (route) => false);
      } catch (e2) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Google sign-in failed: $e2')));
      } finally {
        if (mounted) {
          setState(() => _isRegistering = false);
        }
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _nameController.dispose();
    _phoneController.dispose();
    _usernameController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Colors.purple[700]!;
    final Color accentColor = Colors.teal;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Create Account"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Card(
            elevation: 5,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Welcome!",
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Let's get you started.",
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),

                    _buildStyledTextField(
                      controller: _nameController,
                      label: "Full Name",
                      hint: "Enter your full name",
                      prefixIcon: Icons.person_outline,
                      validator: (value) =>
                      value!.isEmpty ? 'Please enter your name' : null,
                    ),
                    const SizedBox(height: 20),

                    _buildStyledTextField(
                      controller: _usernameController,
                      label: "Username",
                      hint: "Choose a username",
                      prefixIcon: Icons.alternate_email_outlined,
                      validator: (value) =>
                      value!.isEmpty ? 'Please enter a username' : null,
                    ),
                    const SizedBox(height: 20),

                    _buildGenderDropdown(accentColor),
                    const SizedBox(height: 20),

                    _buildPhoneAndOtpSection(primaryColor, accentColor),
                    const SizedBox(height: 20),

                    _buildStyledTextField(
                      controller: _referralController,
                      label: "Referral Code (optional)",
                      hint: "Inviter's ID",
                      prefixIcon: Icons.link,
                    ),
                    const SizedBox(height: 10),

                    if (_otpSent) _buildOtpInputSection(accentColor),
                    const SizedBox(height: 30),

                    ElevatedButton(
                      onPressed: (_isRegisterButtonEnabled && _otpSent && !_isRegistering) ? _register : null,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: (_isRegisterButtonEnabled && _otpSent) ? primaryColor : Colors.grey,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)
                      ),
                      child: _isRegistering
                          ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.black,
                          strokeWidth: 3,
                        ),
                      )
                          : Text(
                        "Register",
                        style: TextStyle(
                          color: (_isRegisterButtonEnabled && _otpSent) ? Colors.black : Colors.white70,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.login),
                      label: const Text('Continue with Google'),
                      onPressed: _isRegistering ? null : _signInWithGoogle,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStyledTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    IconData? prefixIcon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    int? maxLength,
    void Function(String)? onChanged, // Added onChanged parameter
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLength: maxLength,
      style: TextStyle(color: Colors.grey[800]),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400]),
        labelStyle: TextStyle(color: Colors.grey[600]),
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: Colors.grey[500]) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
        ),
        counterText: "",
      ),
      validator: validator,
      onChanged: onChanged, // Passed to TextFormField
    );
  }

  Widget _buildGenderDropdown(Color accentColor) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: 'Gender',
        labelStyle: TextStyle(color: Colors.grey[600]),
        prefixIcon: Icon(Icons.wc_outlined, color: Colors.grey[500]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: accentColor, width: 2),
        ),
      ),
      value: _selectedGender,
      hint: Text('Select Gender', style: TextStyle(color: Colors.grey[400])),
      isExpanded: true,
      items: ['Male', 'Female', 'Other']
          .map((label) => DropdownMenuItem(
        child: Text(label),
        value: label,
      ))
          .toList(),
      onChanged: (value) {
        setState(() {
          _selectedGender = value;
        });
      },
      validator: (value) => value == null ? 'Please select your gender' : null,
    );
  }

  Widget _buildPhoneAndOtpSection(Color primaryColor, Color accentColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildStyledTextField(
                controller: _phoneController,
                label: "Phone Number",
                hint: "Enter 10-digit number",
                prefixIcon: Icons.phone_android_outlined,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your phone number';
                  }
                  if (value.length < 10) {
                    return 'Must be 10 digits';
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(width: 10),
            Container(
              height: 58,
              child: ElevatedButton(
                onPressed: (_secondsRemaining == 0 && !_isSendingOtp) ? _sendOtp : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: _isSendingOtp
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.black,
                    strokeWidth: 2,
                  ),
                )
                    : Text(
                  _secondsRemaining > 0
                      ? 'Wait (${_secondsRemaining}s)'
                      : 'Send OTP',
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
        if (_secondsRemaining == 0 && _otpSent && !_isSendingOtp)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: TextButton(
              onPressed: _sendOtp,
              child: Text('Resend OTP', style: TextStyle(color: Colors.white)),
            ),
          ),


        const SizedBox(height: 20),
        Divider(color: Colors.grey[300]),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => LoginScreen()),
            );
          },
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
              children: [
                const TextSpan(text: "Already have an account?"),
                TextSpan(
                  text: "Login Now",
                  style: TextStyle(
                      color: Colors.purple, // Teal for "Register Now"
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtpInputSection(Color accentColor) {
    // --- Recommendation: Use pinput package here (see previous examples for integration) ---

    // --- Current TextFormField implementation (FIXED) ---
    return _buildStyledTextField(
      controller: _otpController,
      label: "Enter OTP",
      hint: "6-digit code",
      prefixIcon: Icons.password_outlined,
      keyboardType: TextInputType.number,
      maxLength: 6,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter OTP';
        }
        if (value.length != 6) {
          return 'OTP must be 6 digits';
        }
        return null;
      },
      // THIS IS THE FIX: Update _isRegisterButtonEnabled when OTP text changes
      onChanged: (value) {
        setState(() {
          _isRegisterButtonEnabled = value.length == 6;
        });
      },
    );
  }
}
