import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_new_app/Screens/version_selection_screen.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_new_app/main.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'Register_screen.dart';
// Consider adding a package for OTP input:
// import 'package:pinput/pinput.dart';
import 'package:flutter_new_app/main.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final TextEditingController referralController = TextEditingController();

  bool _otpFieldVisible = false;
  bool _isLoginButtonEnabled = false;
  bool _isSendingOtp = false;
  bool _isLoggingIn = false;
  String? _verificationId;

  Timer? _otpTimer;
  int _otpSecondsRemaining = 0;
  late final String _apiBase;

  void _startOtpTimer() {
    _otpSecondsRemaining = 30;
    _otpTimer?.cancel();
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_otpSecondsRemaining == 0) {
        timer.cancel();
        setState(() {});
      } else {
        setState(() => _otpSecondsRemaining--);
      }
    });
  }

  void _sendOtp() async {
    final raw = phoneController.text.trim();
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
      _isSendingOtp = true;
      _isLoginButtonEnabled = false;
      otpController.clear();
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
          _otpFieldVisible = true;
          _isSendingOtp = false;
          _isLoginButtonEnabled = true;
        });
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('phone_for_login', phone);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('OTP sent')));
      },
      codeAutoRetrievalTimeout: (verificationId) {
        _verificationId = verificationId;
      },
    );
  }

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

  void _loginUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    // Ensure OTP is entered if the field is visible
    if (_otpFieldVisible && otpController.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter the 6-digit OTP.")),
      );
      return;
    }
    setState(() => _isLoggingIn = true);
    try {
      if (_verificationId == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Send OTP first')));
        return;
      }
      final credential = PhoneAuthProvider.credential(verificationId: _verificationId!, smsCode: otpController.text.trim());
      final userCred = await FirebaseAuth.instance.signInWithCredential(credential);
      final uid = userCred.user?.uid ?? '';
      final phone = phoneController.text.trim();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', uid);
      await prefs.setString('phone', phone);
      final referral = referralController.text.trim();
      try {
        final token = await FirebaseMessaging.instance.getToken();
        if (token != null) {
          await FirebaseFirestore.instance.collection('users').doc(uid).set({'fcmToken': token}, SetOptions(merge: true));
        }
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
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const VersionSelectionScreen()));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login failed: $e')));
    } finally {
      if (mounted) {
        setState(() => _isLoggingIn = false);
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoggingIn = true);
    try {
      final userCred = await FirebaseAuth.instance.signInWithProvider(GoogleAuthProvider());
      final uid = userCred.user?.uid ?? '';
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', uid);
      await prefs.setString('email', userCred.user?.email ?? '');
      await prefs.setString('name', userCred.user?.displayName ?? '');
      final referral = referralController.text.trim();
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
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const VersionSelectionScreen()));
    } catch (e) {
      try {
        final gUser = await GoogleSignIn().signIn();
        if (gUser == null) {
          setState(() => _isLoggingIn = false);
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
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const VersionSelectionScreen()));
      } catch (e2) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Google sign-in failed: $e2')));
      } finally {
        if (mounted) {
          setState(() => _isLoggingIn = false);
        }
      }
    }
  }

  @override
  void dispose() {
    _otpTimer?.cancel();
    phoneController.dispose();
    otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // --- APPLY THE REGISTER SCREEN COLORS HERE ---
    final Color primaryColor = Colors.purple[700]!; // Same as RegisterScreen
    final Color accentColor = Colors.teal;          // Same as RegisterScreen
    final Color textOnPrimaryColor = Colors.black;  // Text color for yellow background
    final Color textOnAccentColor = Colors.white;   // Text color for teal background (if needed)

    return Scaffold(
      backgroundColor: Colors.grey[100], // Consistent light background
      appBar: AppBar(
        title: const Text("Login"),
        backgroundColor: primaryColor, // Use yellow for AppBar
        foregroundColor: Colors.white, // Black text on yellow AppBar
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
                      "Welcome Back!",
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Sign in to continue.",
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),

                    // Phone Number Input and Send OTP button
                    _buildPhoneInputSection(primaryColor, textOnPrimaryColor), // Pass text color
                    const SizedBox(height: 20),

                    // OTP Field (conditionally shown)
                    if (_otpFieldVisible)
                      _buildOtpInputSection(accentColor), // Accent for focus
                    const SizedBox(height: 10),

                    _buildStyledReferralField(),

                    // Resend OTP text button
                    if (_otpFieldVisible && _otpSecondsRemaining == 0 && !_isSendingOtp)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _sendOtp,
                          child: Text('Resend OTP', style: TextStyle(color: accentColor)), // Use accent color
                        ),
                      ),
                    const SizedBox(height: 30),

                    // Login Button
                    ElevatedButton(
                      onPressed: (_isLoginButtonEnabled && _otpFieldVisible && !_isLoggingIn)
                          ? _loginUser
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: (_isLoginButtonEnabled && _otpFieldVisible) ? primaryColor : Colors.grey, // Yellow when active
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      child: _isLoggingIn
                          ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: textOnPrimaryColor, // Black spinner on yellow
                          strokeWidth: 3,
                        ),
                      )
                          : Text(
                        "Login",
                        style: TextStyle(
                          color: (_isLoginButtonEnabled && _otpFieldVisible) ? textOnPrimaryColor : Colors.white70, // Black text on yellow
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Divider(color: Colors.grey[300]),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.login),
                      label: const Text('Continue with Google'),
                      onPressed: _isLoggingIn ? null : _signInWithGoogle,
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => RegisterScreen()),
                        );
                      },
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: TextStyle(color: Colors.grey[600], fontSize: 14),
                          children: [
                            const TextSpan(text: "Don't have an account? "),
                            TextSpan(
                              text: "Register Now",
                              style: TextStyle(
                                  color: Colors.purple, // Teal for "Register Now"
                                  fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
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

  // Updated to accept textOnPrimaryColor
  Widget _buildPhoneInputSection(Color primaryColor, Color textOnPrimaryColor) {
    return Column(
      children: [
        TextFormField(
          controller: phoneController,
          keyboardType: TextInputType.phone,
          maxLength: 10,
          style: TextStyle(color: Colors.grey[800]),
          decoration: InputDecoration(
            labelText: "Phone Number",
            hintText: "Enter your 10-digit number",
            hintStyle: TextStyle(color: Colors.grey[400]),
            labelStyle: TextStyle(color: Colors.grey[600]),
            prefixIcon: Icon(Icons.phone_android_outlined, color: Colors.grey[500]),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder( // Keep using primary for focus indication
              borderRadius: BorderRadius.circular(8.0),
              borderSide: BorderSide(color: primaryColor, width: 2), // Yellow focus border
            ),
            counterText: "",
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your phone number';
            }
            if (value.length != 10) {
              return 'Phone number must be 10 digits';
            }
            return null;
          },
          // onChanged: (value) { // Keep if needed for other logic
          // },
        ),
        const SizedBox(height: 15),
        ElevatedButton(
          onPressed: _isSendingOtp || _otpSecondsRemaining > 0 ? null : _sendOtp,
          style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor, // Yellow button
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500,color: Colors.white)
          ),
          child: _isSendingOtp
              ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              color: textOnPrimaryColor, // Black spinner on yellow
              strokeWidth: 2,
            ),
          )
              : Text(
            _otpSecondsRemaining > 0
                ? 'Resend OTP in ($_otpSecondsRemaining s)'
                : 'Send OTP',
            style: TextStyle(color: Colors.white ), // Black text on yellow
          ),
        ),
      ],
    );
  }

  Widget _buildOtpInputSection(Color accentColor) { // accentColor is teal
    return TextFormField(
      controller: otpController,
      keyboardType: TextInputType.number,
      maxLength: 6,
      textAlign: TextAlign.center,
      style: TextStyle(color: Colors.grey[800], fontSize: 18, letterSpacing: 10),
      decoration: InputDecoration(
        labelText: 'Enter OTP',
        hintText: "----",
        hintStyle: TextStyle(color: Colors.grey[400], letterSpacing: 10),
        labelStyle: TextStyle(color: Colors.grey[600]),
        prefixIcon: Icon(Icons.password_outlined, color: Colors.grey[500]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: accentColor, width: 2), // Teal focus border
        ),
        counterText: "",
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter the OTP';
        }
        if (value.length != 6) {
          return 'OTP must be 6 digits';
        }
        return null;
      },
      onChanged: (value) {
        setState(() {
          _isLoginButtonEnabled = value.length == 6;
        });
      },
    );
  }
}
  Widget _buildStyledReferralField() {
    return TextFormField(
      controller: referralController,
      decoration: InputDecoration(
        labelText: 'Referral Code (optional)',
        hintText: 'Inviter ID',
        prefixIcon: Icon(Icons.link, color: Colors.grey[500]),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
      ),
    );
  }
