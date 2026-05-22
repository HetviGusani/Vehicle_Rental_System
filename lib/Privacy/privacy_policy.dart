import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Privacy Policy")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('''
Privacy Policy

Last Updated: April 2026

Welcome to our application. Your privacy is important to us, and we are committed to protecting your personal information.
''', style: TextStyle(fontSize: 14, height: 1.6)),
              const Text(
                "1. Information We Collect",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Text(
                "We may collect personal information such as your name, email address, and usage data to provide and improve our services.",
                style: TextStyle(fontSize: 14, height: 1.6),
              ),
              const SizedBox(height: 20),
              const Text(
                "2. How We Use Your Information",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Text(
                "We use your information to:",
                style: TextStyle(fontSize: 14, height: 1.6),
              ),
              const Text(
                "→ Provide and maintain our services\n→ Communicate with you\n→ Analyze usage to improve our app",
                style: TextStyle(fontSize: 14, height: 1.6),
              ),
              const SizedBox(height: 20),
              const Text(
                "3. Data Sharing",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Text(
                "We do not sell your personal information. However, we may share data with:\n→ Service providers who help us operate our app\n→ Law enforcement if required by law",
                style: TextStyle(fontSize: 14, height: 1.6),
              ),
              const SizedBox(height: 20),
              const Text(
                "4. Data Security",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Text(
                "We implement appropriate security measures to protect your data. However, no system is completely secure",
                style: TextStyle(fontSize: 14, height: 1.6),
              ),
              const SizedBox(height: 20),
              const Text(
                "5. Your Rights",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Text(
                "→ Access your data",
                style: TextStyle(fontSize: 14, height: 1.6),
              ),
              const SizedBox(height: 20),
              const Text(
                "6. Cookies & Tracking",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Text(
                "We may use cookies or similar technologies to enhance user experience.",
                style: TextStyle(fontSize: 14, height: 1.6),
              ),
              const SizedBox(height: 20),
              const Text(
                "7. Third-Party Services",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Text(
                "Our app may use third-party services (like Firebase) which have their own privacy policies",
              ),
              const SizedBox(height: 20),
              const Text(
                "8. Changes to This Policy",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const Text(
                "We may update this Privacy Policy from time to time. Updates will be posted in the app.",
              ),
              const SizedBox(height: 20),
              const Text(
                "9. Contact Us",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "If you have any questions about this Privacy Policy, please contact us:",
                          ),
                          GestureDetector(
                            onTap: _launchEmail,
                            child: const Text(
                              "support@DriveHub.com",
                              style: TextStyle(
                                fontSize: 14,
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
                "Thank you for trusting us with your information. We are committed to protecting your privacy and providing you with a great experience.",
                style: TextStyle(fontSize: 14, height: 1.6),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'support@DriveHub.com',
      queryParameters: {'subject': 'Support Request - DriveHub'},
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      debugPrint('Could not launch email client');
    }
  }
}
