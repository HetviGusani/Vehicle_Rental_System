import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vehicle/screens/homescreen.dart';
import '../utils/colors.dart';

class VehicleDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> data;
  final String name;
  final String email;

  const VehicleDetailsScreen({
    super.key,
    required this.data,
    required this.name,
    required this.email,
  });

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  late Razorpay _razorpay;

  String bookingType = "1day";
  TextEditingController kmController = TextEditingController();

  DateTime? selectedDate;
  DateTime? startDate;
  DateTime? endDate;

  bool wantDriver = false;
  String? selectedDriverId; // Firestore doc ID
  String? selectedDriverName; // display name

  // ── NEW: list of available drivers fetched from Firestore ──────────────────
  List<Map<String, dynamic>> availableDrivers = [];
  bool loadingDrivers = false;

  double total = 0;

  @override
  void initState() {
    super.initState();
    _fetchAvailableDrivers(); // load drivers on screen open
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    kmController.dispose();
    super.dispose();
  }

  // ─── FETCH AVAILABLE DRIVERS ──────────────────────────────────────────────
  Future<void> _fetchAvailableDrivers() async {
    setState(() => loadingDrivers = true);
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('drivers')
          .where('status', isEqualTo: 'available')
          .get();

      setState(() {
        availableDrivers = snapshot.docs.map((doc) {
          return {
            'id': doc.id,
            'name': doc['name'] ?? 'Unknown',
            'phone': doc['phone'] ?? '',
            'experience': doc['experience'] ?? '',
            'licenseNumber': doc['licenseNumber'] ?? '',
          };
        }).toList();
        loadingDrivers = false;
      });
    } catch (e) {
      debugPrint("Error fetching drivers: $e");
      setState(() => loadingDrivers = false);
    }
  }

  // ─── SET DRIVER STATUS ────────────────────────────────────────────────────
  Future<void> _setDriverStatus(String driverDocId, String status) async {
    try {
      await FirebaseFirestore.instance
          .collection('drivers')
          .doc(driverDocId)
          .update({'status': status});
    } catch (e) {
      debugPrint("Error updating driver status: $e");
    }
  }

  // ─── PAYMENT SUCCESS ──────────────────────────────────────────────────────
  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    final db = FirebaseFirestore.instance;

    final DateTime bookingEnd = bookingType == "1day"
        ? DateTime(
            selectedDate!.year,
            selectedDate!.month,
            selectedDate!.day + 1,
          )
        : DateTime(endDate!.year, endDate!.month, endDate!.day + 1);
    final DateTime bookingStart = bookingType == "1day"
        ? selectedDate!
        : startDate!;

    // 1️⃣ Save to Active Bookings (include driverDocId for auto-release)
    final bookingRef = await db.collection('Active Bookings').add({
      'vehicleId': widget.data['vehicleId'] ?? widget.data['id'] ?? '',
      'vehicleName': widget.data['vehicleName'],
      'vehicleNumber': widget.data['vehicleNumber'],
      'bookingType': bookingType,
      'startDate': Timestamp.fromDate(bookingStart),
      'endDate': Timestamp.fromDate(bookingEnd),
      'totalAmount': total,
      'paymentId': response.paymentId,
      'withDriver': wantDriver,
      'driverDocId': selectedDriverId ?? '', // ← store doc ID for release
      'driverName': selectedDriverName ?? '',
      'km': bookingType == "1day" ? kmController.text : '',
      'bookedAt': FieldValue.serverTimestamp(),
      'status': 'active',
    });

    // 💰 Save to Payments collection
    await db.collection('payments').add({
      'bookingId': bookingRef.id,
      'vehicleId': widget.data['vehicleId'] ?? widget.data['id'] ?? '',
      'vehicleName': widget.data['vehicleName'],
      'vehicleNumber': widget.data['vehicleNumber'],
      'bookingType': bookingType,
      'startDate': Timestamp.fromDate(bookingStart),
      'endDate': Timestamp.fromDate(bookingEnd),
      'amount': total,
      'paymentId': response.paymentId,
      'paymentMethod': 'Razorpay',
      'withDriver': wantDriver,
      'driverName': selectedDriverName ?? '',
      'customerName': widget.name,
      'customerEmail': widget.email,
      'km': bookingType == "1day" ? kmController.text : '',
      'paidAt': FieldValue.serverTimestamp(),
      'status': 'paid',
    });

    // 2️⃣ Mark driver as "onTrip" if one was selected
    if (wantDriver && selectedDriverId != null) {
      await _setDriverStatus(selectedDriverId!, 'onTrip');
    }

    // 3️⃣ Update vehicle availability
    final vehicleId = widget.data['vehicleId'] ?? widget.data['id'];

    if (vehicleId != null && vehicleId.toString().isNotEmpty) {
      await db.collection('vehicle').doc(vehicleId.toString()).set({
        'availability': 'Booked',
      }, SetOptions(merge: true));
    } else {
      final vehicleNumber = widget.data['vehicleNumber'];
      if (vehicleNumber != null) {
        final query = await db
            .collection('vehicle')
            .where('vehicleNumber', isEqualTo: vehicleNumber)
            .limit(1)
            .get();

        if (query.docs.isNotEmpty) {
          await query.docs.first.reference.update({'availability': 'Booked'});
          _scheduleAutoRelease(
            bookingDocId: bookingRef.id,
            vehicleDocId: query.docs.first.id,
            driverDocId: wantDriver ? selectedDriverId : null,
            endDate: bookingEnd,
          );
          if (mounted) _navigateHome();
          return;
        }
      }
    }

    // 4️⃣ Schedule auto-release (vehicle + driver)
    _scheduleAutoRelease(
      bookingDocId: bookingRef.id,
      vehicleDocId: vehicleId?.toString(),
      driverDocId: wantDriver ? selectedDriverId : null,
      endDate: bookingEnd,
    );

    // 5️⃣ Navigate home
    if (mounted) _navigateHome();
  }

  // ─── AUTO-RELEASE AFTER END DATE ─────────────────────────────────────────
  void _scheduleAutoRelease({
    required String bookingDocId,
    required String? vehicleDocId,
    required String? driverDocId, // ← NEW param
    required DateTime endDate,
  }) {
    final now = DateTime.now();
    final delay = endDate.isAfter(now)
        ? endDate.difference(now)
        : Duration.zero;

    Future.delayed(delay, () async {
      final db = FirebaseFirestore.instance;
      try {
        // Delete booking
        await db.collection('Active Bookings').doc(bookingDocId).delete();

        // Release vehicle
        if (vehicleDocId != null) {
          await db.collection('vehicle').doc(vehicleDocId).set({
            'availability': 'Available',
          }, SetOptions(merge: true));
        }

        // ── NEW: Release driver back to "available" ──────────────────────────
        if (driverDocId != null && driverDocId.isNotEmpty) {
          await _setDriverStatus(driverDocId, 'available');
        }
      } catch (e) {
        debugPrint("Auto-release error: $e");
      }
    });
  }

  // ─── NAVIGATE HOME ────────────────────────────────────────────────────────
  Future<void> _navigateHome() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('userEmail') ?? widget.email;
    final name = prefs.getString('userName') ?? widget.name;
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => HomeScreen(name: name, email: email),
      ),
      (route) => false,
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Payment Failed: ${response.message}")),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {}

  void openCheckout() {
    var options = {
      'key': 'rzp_test_Sgyjog319ozrLX',
      'amount': (total * 100).toInt(),
      'name': 'Vehicle Rental',
      'description': 'Booking Payment',
      'currency': 'INR',
      'prefill': {'contact': '9408243434', 'email': 'hgusani05@gmail.com'},
      'method': {'upi': true, 'card': true, 'netbanking': true, 'wallet': true},
      'external': {
        'wallets': ['paytm'],
      },
    };
    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint("Razorpay error: $e");
    }
  }

  String _formatTimestamp(dynamic value) {
    if (value == null) return "-";
    if (value is Timestamp) {
      final dt = value.toDate();
      return "${dt.day}/${dt.month}/${dt.year}";
    }
    return value.toString();
  }

  void calculateTotal() {
    double perKm = double.tryParse(widget.data['chargesPerKm'].toString()) ?? 0;
    double perDay =
        double.tryParse(widget.data['chargesPerDay'].toString()) ?? 0;
    double driverCharge =
        double.tryParse(widget.data['driverCharges'].toString()) ?? 0;

    double result = 0;

    if (bookingType == "1day") {
      double km = double.tryParse(kmController.text) ?? 0;
      result = km * perKm;
    } else {
      if (startDate != null && endDate != null) {
        int days = endDate!.difference(startDate!).inDays + 1;
        result = days * perDay;
      }
    }

    if (wantDriver) result += driverCharge;

    setState(() => total = result);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // BUILD
  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final imageBase64 = data['imageBase64'];
    final bool isAvailable = data['availability'] == 'Available';

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: Stack(
              children: [
                SizedBox(
                  height: double.infinity,
                  width: double.infinity,
                  child: imageBase64 != null
                      ? Image.memory(
                          base64Decode(imageBase64),
                          fit: BoxFit.cover,
                        )
                      : Container(
                          color: AppColors.primary.withOpacity(0.1),
                          child: const Icon(Icons.directions_car, size: 80),
                        ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.35),
                        ],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.85),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 40,
                  right: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isAvailable ? Colors.green : Colors.red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isAvailable ? "Available" : "Booked",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            flex: 6,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: 12, bottom: 8),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 6, 18, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['vehicleName'] ?? "-",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.pin,
                                size: 15,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                data['vehicleNumber'] ?? "-",
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Icon(
                                Icons.local_gas_station,
                                size: 15,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                data['fuelType'] ?? "-",
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              _priceCard(
                                "Per Km",
                                "₹${data['chargesPerKm'] ?? '-'}",
                              ),
                              const SizedBox(width: 10),
                              _priceCard(
                                "Per Day",
                                "₹${data['chargesPerDay'] ?? '-'}",
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            "Vehicle Info",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            childAspectRatio: 2.8,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            children: [
                              _infoCard(
                                Icons.category,
                                "Type",
                                data['vehicleType'] ?? "-",
                              ),
                              _infoCard(
                                Icons.local_gas_station,
                                "Fuel",
                                data['fuelType'] ?? "-",
                              ),
                              _infoCard(
                                Icons.shield,
                                "Insurance",
                                _formatTimestamp(data['insuranceDate']),
                              ),
                              _infoCard(
                                Icons.access_time,
                                "Added",
                                _formatTimestamp(data['createdAt']),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            "Book This Vehicle",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: ChoiceChip(
                                  label: const Text("1 Day"),
                                  selected: bookingType == "1day",
                                  onSelected: (_) {
                                    setState(() => bookingType = "1day");
                                    calculateTotal();
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ChoiceChip(
                                  label: const Text("Multiple Days"),
                                  selected: bookingType == "multiple",
                                  onSelected: (_) {
                                    setState(() => bookingType = "multiple");
                                    calculateTotal();
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 15),
                          if (bookingType == "1day") ...[
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey.shade200,
                                foregroundColor: Colors.black,
                              ),
                              onPressed: () async {
                                selectedDate = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime(2100),
                                );
                                setState(() {});
                              },
                              child: Text(
                                selectedDate == null
                                    ? "Select Date"
                                    : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: kmController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: "Enter KM",
                                filled: true,
                                fillColor: Colors.grey.shade100,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onChanged: (_) => calculateTotal(),
                            ),
                          ],
                          if (bookingType == "multiple") ...[
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      startDate = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime(2100),
                                      );
                                      setState(() {});
                                      calculateTotal();
                                    },
                                    child: Text(
                                      startDate == null
                                          ? "Start Date"
                                          : "${startDate!.day}/${startDate!.month}",
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () async {
                                      endDate = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime(2100),
                                      );
                                      setState(() {});
                                      calculateTotal();
                                    },
                                    child: Text(
                                      endDate == null
                                          ? "End Date"
                                          : "${endDate!.day}/${endDate!.month}",
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 15),

                          // ── Need Driver toggle ─────────────────────────────
                          SwitchListTile(
                            title: const Text("Need Driver?"),
                            value: wantDriver,
                            onChanged: (val) {
                              setState(() {
                                wantDriver = val;
                                if (!val) {
                                  // reset selection when toggled off
                                  selectedDriverId = null;
                                  selectedDriverName = null;
                                }
                              });
                              calculateTotal();
                            },
                          ),

                          // ── Driver dropdown (dynamic from Firestore) ───────
                          if (wantDriver) ...[
                            loadingDrivers
                                ? const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                : availableDrivers.isEmpty
                                ? Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade50,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Colors.orange.shade200,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.info_outline,
                                          color: Colors.orange.shade700,
                                        ),
                                        const SizedBox(width: 8),
                                        const Text(
                                          "No drivers available right now",
                                          style: TextStyle(
                                            color: Colors.orange,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : DropdownButtonFormField<String>(
                                    value: selectedDriverId,
                                    hint: const Text("Select Driver"),
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: Colors.grey.shade100,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 12,
                                          ),
                                    ),
                                    items: availableDrivers.map((driver) {
                                      return DropdownMenuItem<String>(
                                        value: driver['id'],
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              driver['name'],
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      setState(() {
                                        selectedDriverId = val;
                                        selectedDriverName = availableDrivers
                                            .firstWhere(
                                              (d) => d['id'] == val,
                                            )['name'];
                                      });
                                    },
                                  ),
                            const SizedBox(height: 8),
                          ],

                          const SizedBox(height: 20),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "Total: ₹$total",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isAvailable
                                    ? AppColors.primary
                                    : Colors.grey.shade400,
                                foregroundColor: AppColors.cardBg,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              onPressed: !isAvailable
                                  ? null
                                  : () {
                                      if (bookingType == "1day" &&
                                          selectedDate == null) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text("Please select date"),
                                          ),
                                        );
                                        return;
                                      }
                                      if (bookingType == "multiple" &&
                                          (startDate == null ||
                                              endDate == null)) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Please select dates",
                                            ),
                                          ),
                                        );
                                        return;
                                      }
                                      // Validate driver selection if toggle is on
                                      if (wantDriver &&
                                          selectedDriverId == null) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Please select a driver",
                                            ),
                                          ),
                                        );
                                        return;
                                      }
                                      if (total == 0) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Enter valid details",
                                            ),
                                          ),
                                        );
                                        return;
                                      }
                                      openCheckout();
                                    },
                              child: Text(
                                isAvailable ? "Book Now" : "Already Booked",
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
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _priceCard(String label, String amount) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 2),
            Text(
              amount,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
