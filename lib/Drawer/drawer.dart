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

  const AppDrawer({super.key, required this.name});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final user = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
              ),
            ),
            accountName: Text(widget.name),
            accountEmail: Text(user?.email ?? ""),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                widget.name.isNotEmpty ? widget.name[0].toUpperCase() : "",
                style: const TextStyle(fontSize: 24, color: AppColors.primary),
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.home, color: AppColors.primary),
            title: Text("Home"),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: Icon(Icons.person),
            title: Text("Profile"),
            onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
            },
          ),
          ListTile(
            leading: Icon(Icons.verified_user, color: AppColors.primary),
            title: Text("Privacy Policy"),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
              );
            },
          ),
          ListTile(
            leading: Icon(Icons.description_sharp, color: AppColors.primary),
            title: Text("Terms & Conditions"),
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
          ListTile(
            leading: Icon(Icons.contact_support_sharp),
            title: Text("Contact Us"),
            onTap: () {
              // Implement contact us functionality
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutUsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.primary),
            title: const Text("Logout"),
            onTap: () async {
              _logout(context);
            },
          ),
        ],
      ),
    );
  }

  void _logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);

    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }
}
