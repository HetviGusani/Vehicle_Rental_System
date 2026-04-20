import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

import 'package:vehicle/screens/login.dart';
import 'package:vehicle/utils/colors.dart';
import 'homescreen.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _carController;
  late AnimationController _textController;

  late Animation<Offset> _carAnimation;
  late Animation<double> _textOpacity;
  late Animation<double> _textScale;

  @override
  void initState() {
    super.initState();

    // Car animation (slide)
    _carController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _carAnimation = Tween<Offset>(
      begin: const Offset(-2, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _carController, curve: Curves.easeOut));

    // Text animation (fade + scale)
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _textOpacity = Tween<double>(begin: 0, end: 1).animate(_textController);

    _textScale = Tween<double>(begin: 0.8, end: 1).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );

    // Start animations
    _carController.forward();
    Future.delayed(const Duration(milliseconds: 800), () {
      _textController.forward();
    });

    // Check internet then navigate
    _checkInternetAndProceed();
  }

  @override
  void dispose() {
    _carController.dispose();
    _textController.dispose();
    super.dispose();
  }

  // ─── Internet Check ───────────────────────────────────────────────────────

  Future<void> _checkInternetAndProceed() async {
    final List<ConnectivityResult> result =
    await Connectivity().checkConnectivity();

    final bool isConnected =
        result.isNotEmpty && result.any((r) => r != ConnectivityResult.none);

    if (!isConnected) {
      if (mounted) _showNoInternetDialog();
      return;
    }

    await _checkLoginAndNavigate();
  }

  Future<void> _checkLoginAndNavigate() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    final String name = prefs.getString('userName') ?? '';
    final String email = prefs.getString('userEmail') ?? '';

    await Future.delayed(const Duration(seconds: 3));

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => isLoggedIn
              ? HomeScreen(name: name, email: email)
              : const LoginScreen(),
        ),
      );
    }
  }

  // ─── No Internet Dialog ───────────────────────────────────────────────────

  void _showNoInternetDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, color: AppColors.primary, size: 50),
                const SizedBox(height: 15),
                const Text(
                  "No Internet Connection",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  "Please check your connection and try again.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    /// RETRY
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.of(dialogContext).pop(); // close dialog first
                          await Future.delayed(
                            const Duration(milliseconds: 300),
                          );
                          _checkInternetAndProceed(); // retry
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text("Retry"),
                      ),
                    ),
                    const SizedBox(width: 10),

                    /// CLOSE
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                        },
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text("Close"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🚗 Car Animation
            SlideTransition(
              position: _carAnimation,
              child: Image.asset(
                "assets/images/car.png",
                width: 180,
                height: 120,
              ),
            ),

            // 📝 Text Animation
            Transform.translate(
              offset: const Offset(-40, 0),
              child: FadeTransition(
                opacity: _textOpacity,
                child: ScaleTransition(
                  scale: _textScale,
                  child: RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: "DRIVE",
                          style: TextStyle(
                            color: AppColors.tealBlue,
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: "HUB",
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}