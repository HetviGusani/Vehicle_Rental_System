import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Privacy/Terms.dart';
import '../Privacy/about_us.dart';
import '../Privacy/privacy_policy.dart';
import '../Profile/profile_dart.dart';
import '../screens/login.dart';
import '../utils/colors.dart';

class AppDrawer extends StatefulWidget {
  final String name;

  const AppDrawer({
    super.key,
    required this.name,
  });

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [

          // HEADER
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.secondary,
                ],
              ),
            ),

            accountName: Text(
              widget.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            accountEmail: Text(user?.email ?? ""),

            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                widget.name.isNotEmpty
                    ? widget.name[0].toUpperCase()
                    : "",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),

          // HOME
          ListTile(
            leading: const Icon(
              Icons.home,
              color: AppColors.primary,
            ),
            title: const Text("Home"),
            onTap: () {
              Navigator.pop(context);
            },
          ),

          // PROFILE
          ListTile(
            leading: const Icon(
              Icons.person,
              color: AppColors.primary,
            ),
            title: const Text("Profile"),
            onTap: () {
              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfileScreen(
                    name: widget.name,
                    email: user?.email ?? "",
                  ),
                ),
              );
            },
          ),

          // PRIVACY POLICY
          ListTile(
            leading: const Icon(
              Icons.verified_user,
              color: AppColors.primary,
            ),
            title: const Text("Privacy Policy"),
            onTap: () {
              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PrivacyPolicyScreen(),
                ),
              );
            },
          ),

          // TERMS & CONDITIONS
          ListTile(
            leading: const Icon(
              Icons.description,
              color: AppColors.primary,
            ),
            title: const Text("Terms & Conditions"),
            onTap: () {
              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const TermsConditionsScreen(),
                ),
              );
            },
          ),

          // ABOUT US
          ListTile(
            leading: const Icon(
              Icons.info,
              color: AppColors.primary,
            ),
            title: const Text("About Us"),
            onTap: () {
              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AboutUsScreen(),
                ),
              );
            },
          ),

          // LOGOUT
          ListTile(
            leading: const Icon(
              Icons.logout,
              color: Colors.red,
            ),
            title: const Text("Logout",style: TextStyle(color: Colors.red),),
            onTap: () async {
              await _logout(context);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {

    // Shared Preferences
    SharedPreferences prefs =
    await SharedPreferences.getInstance();

    await prefs.setBool('isLoggedIn', false);

    // Firebase Logout
    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
          (route) => false,
    );
  }
}