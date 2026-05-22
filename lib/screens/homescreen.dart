import 'dart:convert';

import 'package:DriveHub/screens/vehicle_details_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Drawer/drawer.dart';
import '../Privacy/about_us.dart';
import '../Profile/profile_dart.dart';
import '../utils/colors.dart';
import 'login.dart';

class HomeScreen extends StatefulWidget {
  final String name;
  final String email;

  const HomeScreen({super.key, required this.name, required this.email});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ── Bottom Nav ──
  int _currentIndex = 0;

  String _selectedFilter = 'All';

  final List<Map<String, dynamic>> _filterOptions = [
    {'label': 'All', 'icon': Icons.apps},
    {'label': 'Car', 'icon': Icons.directions_car},
    {'label': 'Bike', 'icon': Icons.two_wheeler},
    {'label': 'Scooter', 'icon': Icons.electric_scooter},
  ];

  final CollectionReference _vehicleCollection = FirebaseFirestore.instance
      .collection('vehicle');

  @override
  void initState() {
    super.initState();
    autoReleaseExpiredBookings();
  }

  // ── Page switcher ──
  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _homeBody();
      case 1:
        return _profileBody();
      case 2:
        return _aboutUsBody();
      default:
        return _homeBody();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text(
          _currentIndex == 0
              ? "Find Your Ride ✨"
              : _currentIndex == 1
              ? "My Profile"
              : "About Us",
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == "logout") _logout(context);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: "logout",
                child: Row(
                  children: [
                    Icon(Icons.logout_outlined, color: Colors.red),
                    SizedBox(width: 10),
                    Text(
                      "Logout",
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      body: _buildBody(),

      // ── Bottom Navigation Bar ──
      // Replace your existing bottomNavigationBar with this:
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == 0) {
            setState(() => _currentIndex = 0); // stay on home
          } else if (index == 1) {
            setState(() => _currentIndex = 0); // reset highlight
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    ProfileScreen(name: widget.name, email: widget.email),
              ),
            );
          } else if (index == 2) {
            setState(() => _currentIndex = 0); // reset highlight
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AboutUsScreen()),
            );
          }
        },
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        elevation: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline),
            activeIcon: Icon(Icons.info),
            label: 'About Us',
          ),
        ],
      ),

      drawer: AppDrawer(name: widget.name),
    );
  }

  // ─────────────────────────────────────────
  // ── HOME TAB ──
  // ─────────────────────────────────────────
  Widget _homeBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Welcome Banner
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.accent],
            ),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome back,",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 22,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                widget.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "Vehicles Near You",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Filter Chips
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _filterOptions.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final option = _filterOptions[index];
              final bool isSelected = _selectedFilter == option['label'];

              return GestureDetector(
                onTap: () => setState(() => _selectedFilter = option['label']),
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 200),
                  scale: isSelected ? 1.05 : 1.0,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? LinearGradient(
                              colors: [
                                AppColors.primary,
                                AppColors.primary.withOpacity(0.8),
                              ],
                            )
                          : null,
                      color: isSelected ? null : Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : Colors.grey.shade300,
                      ),
                      boxShadow: [
                        if (isSelected)
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        else
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          option['icon'] as IconData,
                          size: 16,
                          color: isSelected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          option['label'],
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // Vehicle List
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _vehicleCollection
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text(
                    "No vehicles added yet",
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                );
              }

              final allDocs = snapshot.data!.docs;
              final filteredDocs = _selectedFilter == 'All'
                  ? allDocs
                  : allDocs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      return (data['vehicleType'] ?? '')
                              .toString()
                              .toLowerCase() ==
                          _selectedFilter.toLowerCase();
                    }).toList();

              if (filteredDocs.isEmpty) {
                return Center(
                  child: Text(
                    "No ${_selectedFilter.toLowerCase()}s available",
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: filteredDocs.length,
                itemBuilder: (context, index) {
                  final data = {
                    ...filteredDocs[index].data() as Map<String, dynamic>,
                    'vehicleId': filteredDocs[index].id,
                  };
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => VehicleDetailsScreen(
                              data: data,
                              name: widget.name,
                              email: widget.email,
                            ),
                          ),
                        );
                      },
                      child: _vehicleCard(data),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────
  // ── PROFILE TAB ──
  // ─────────────────────────────────────────
  Widget _profileBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),

          // Avatar
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.primary.withOpacity(0.15),
            child: Text(
              widget.name.isNotEmpty ? widget.name[0].toUpperCase() : 'U',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            widget.name,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.email,
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),

          const SizedBox(height: 30),

          // Info Cards
          _profileInfoCard(Icons.person_outline, "Full Name", widget.name),
          const SizedBox(height: 12),
          _profileInfoCard(Icons.email_outlined, "Email", widget.email),

          const SizedBox(height: 30),

          // Logout Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout_outlined),
              label: const Text("Logout"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade50,
                foregroundColor: Colors.red,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: Colors.red.shade200),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileInfoCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // ── ABOUT US TAB ──
  // ─────────────────────────────────────────
  Widget _aboutUsBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.accent],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Icon(Icons.directions_car, color: Colors.white, size: 48),
                const SizedBox(height: 12),
                const Text(
                  "Vehicle Rental App",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "Version 1.0.0",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          _aboutSection(
            Icons.info_outline,
            "About the App",
            "Our Vehicle Rental App makes it easy to find, book, and manage vehicle rentals. "
                "Browse a wide selection of cars, bikes, and scooters available near you.",
          ),

          const SizedBox(height: 16),

          _aboutSection(
            Icons.star_outline,
            "Our Mission",
            "We aim to provide a seamless and affordable vehicle rental experience, "
                "connecting vehicle owners with customers in a trustworthy marketplace.",
          ),

          const SizedBox(height: 16),

          _aboutSection(
            Icons.support_agent_outlined,
            "Contact Support",
            "Need help? Reach us at support@vehicleapp.com or call +91 98765 43210. "
                "We're available Monday to Saturday, 9 AM – 6 PM.",
          ),

          const SizedBox(height: 16),

          _aboutSection(
            Icons.privacy_tip_outlined,
            "Privacy Policy",
            "We value your privacy. All your personal data is encrypted and never shared "
                "with third parties without your consent.",
          ),

          const SizedBox(height: 30),

          Center(
            child: Text(
              "© 2025 Vehicle Rental App. All rights reserved.",
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _aboutSection(IconData icon, String title, String description) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────
  // ── VEHICLE CARD ──
  // ─────────────────────────────────────────
  Widget _vehicleCard(Map<String, dynamic> data) {
    final bool isAvailable = data['availability'] == 'Available';
    final String? imageBase64 = data['imageBase64'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: imageBase64 != null && imageBase64.isNotEmpty
                ? Image.memory(
                    base64Decode(imageBase64),
                    height: 240,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                : Container(
                    height: 170,
                    color: AppColors.primary.withOpacity(0.1),
                    child: Icon(
                      Icons.directions_car,
                      size: 60,
                      color: AppColors.primary,
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      data['vehicleName'] ?? '-',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isAvailable
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isAvailable ? "Available" : "Booked",
                        style: TextStyle(
                          color: isAvailable ? Colors.green : Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.pin, size: 14, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      data['vehicleNumber'] ?? '',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.local_gas_station,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      data['fuelType'] ?? '',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    _chip("₹${data['chargesPerKm']}/km"),
                    _chip("₹${data['chargesPerDay']}/day"),
                    if (data['wantDriver'] == 'Yes')
                      _chip("Driver ₹${data['driverCharges']}"),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.primary,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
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

  Future<void> autoReleaseExpiredBookings() async {
    final db = FirebaseFirestore.instance;
    final now = Timestamp.now();
    try {
      final expired = await db
          .collection('Active Bookings')
          .where('endDate', isLessThan: now)
          .where('status', isEqualTo: 'active')
          .get();
      for (final doc in expired.docs) {
        final vehicleId = doc.data()['vehicleId']?.toString() ?? '';
        if (vehicleId.isNotEmpty) {
          await db.collection('vehicle').doc(vehicleId).set({
            'availability': 'Available',
          }, SetOptions(merge: true));
        }
        try {
          await doc.reference.delete();
        } on FirebaseException catch (e) {
          debugPrint('Booking doc already gone (${doc.id}): ${e.code}');
        }
      }
    } on FirebaseException catch (e) {
      debugPrint('autoReleaseExpiredBookings error: ${e.code} — ${e.message}');
    }
  }
}
