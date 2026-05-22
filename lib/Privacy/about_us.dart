import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  Future<void> _launchEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'support@DriveHub.com',
      queryParameters: {
        'subject': 'Support Request - DriveHub',
      },
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      debugPrint('Could not launch email client');
    }
  }

  Widget buildSection(String title, String content, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 26, color: Colors.blue),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  content,
                  style: const TextStyle(fontSize: 14, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("About Us"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 10),

              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.blue.shade100,
                child: const Icon(Icons.directions_car, size: 40, color: Colors.blue),
              ),

              const SizedBox(height: 12),

              const Text(
                "DriveHub",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 6),

              const Text(
                "Smart Vehicle Booking Solution",
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 20),

              buildSection(
                "Who We Are",
                "We are a platform that provides easy and reliable vehicle booking services. Our goal is to make transportation simple, affordable, and accessible for everyone.",
                Icons.info_outline,
              ),

              buildSection(
                "Our Mission",
                "To deliver a seamless and hassle-free vehicle booking experience with transparency, safety, and convenience.",
                Icons.flag_outlined,
              ),

              buildSection(
                "What We Offer",
                "• Car, Bike, and Scooter rentals\n• Professional drivers (optional)\n• Flexible booking options\n• Affordable pricing",
                Icons.local_offer_outlined,
              ),

              buildSection(
                "Why Choose Us",
                "• Easy booking process\n• Trusted vehicles\n• 24/7 support\n• Secure payments",
                Icons.star_outline,
              ),

              // ✅ Contact section with tappable email
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.email_outlined, size: 26, color: Colors.blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Contact Us",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            "Email:",
                            style: TextStyle(fontSize: 14, height: 1.5),
                          ),
                          GestureDetector(
                            onTap: _launchEmail,
                            child: const Text(
                              "support@DriveHub.com",
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: Colors.blue,
                                decoration: TextDecoration.underline,
                                decorationColor: Colors.blue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "© 2026 DriveHub. All rights reserved.",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}