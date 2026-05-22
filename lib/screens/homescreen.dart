import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vehicle/Drawer/drawer.dart';
import 'package:vehicle/screens/vehicle_details_screen.dart';
import 'package:vehicle/utils/colors.dart';

import 'login.dart';

class HomeScreen extends StatefulWidget {
  final String name;
  final String email;

  const HomeScreen({super.key, required this.name, required this.email});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
    autoReleaseExpiredBookings(); // runs silently every time app opens
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg, // ✅ SOFT WHITE BACKGROUND
      // ── AppBar ──
      appBar: AppBar(
        title: const Text(
          "Find Your Ride ✨",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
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

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Welcome Banner ──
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
                SizedBox(width: 10),
                Text(
                  widget.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                // ── Stats ──
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ── Title ──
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

          // ── Filter Chips ──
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
                  onTap: () {
                    setState(() => _selectedFilter = option['label']);
                  },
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

          // ── Vehicle List ──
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

                // ── Filter logic ──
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
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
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
      ),
      drawer: AppDrawer(name : widget.name),
    );
  }

  // ── VEHICLE CARD ──
  Widget _vehicleCard(Map<String, dynamic> data) {
    final bool isAvailable = data['availability'] == 'Available';
    final String? imageBase64 = data['imageBase64'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white, // ✅ WHITE CARD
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
          // IMAGE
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
                // NAME + STATUS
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

                // INFO ROW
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

                // CHARGES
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

  Widget _statChip(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 11,
              ),
            ),
          ],
        ),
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
          // ✅ Use set+merge instead of update — never throws not-found
          await db.collection('vehicle').doc(vehicleId).set({
            'availability': 'Available',
          }, SetOptions(merge: true));
        }
        // ✅ Wrap delete in try-catch in case doc was already removed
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
