import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Privacy Policy")),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Text('''
Privacy Policy

Last Updated: April 2026

Welcome to our application. Your privacy is important to us, and we are committed to protecting your personal information.

1. Information We Collect
We may collect the following types of information:
- Personal details (Name, Email)
- Booking or transaction data

2. How We Use Your Information
We use your information to:
- Provide and improve our services
- Process bookings and transactions
- Communicate with you
- Ensure security and prevent fraud

3. Data Sharing
We do not sell your personal information. However, we may share data with:
- Service providers (for app functionality)
- Legal authorities if required by law

4. Data Security
We implement appropriate security measures to protect your data. However, no system is completely secure.

5. Your Rights
You have the right to:
- Access your data

6. Cookies & Tracking
We may use cookies or similar technologies to enhance user experience.

7. Third-Party Services
Our app may use third-party services (like Firebase) which have their own privacy policies.

8. Changes to This Policy
We may update this Privacy Policy from time to time. Updates will be posted in the app.

9. Contact Us
If you have any questions about this Privacy Policy, please contact us at:
support@yourapp.com

Thank you for using our app.
            ''', style: TextStyle(fontSize: 14, height: 1.6)),
        ),
      ),
    );
  }
}
