import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vehicle/utils/colors.dart';

import 'login.dart';

class HomeScreen extends StatefulWidget {
  final String name;
  final String email;

  HomeScreen({super.key, required this.name, required this.email});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dashboard"),
        actions: [
          PopupMenuButton<String>(
            position: PopupMenuPosition.under,
            onSelected: (value) {
              if (value == "profile") {
                print("Profile clicked");
              } else if (value == "logout") {
                print("Logout clicked");
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: "logout",
                child: Row(
                  children: [
                    Icon(Icons.logout_outlined,size: 20,color: Colors.red,),
                    SizedBox(width: 10,),
                    Text("Logout",style: TextStyle(fontSize: 20,color: Colors.red),),
                  ],
                ),
                onTap: () => _logout(context),
              ),
            ],
          ),
        ],
      ),
      body: Center(child: Text("Home Screen")),
    );
  }

  void _logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);

    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }
}
