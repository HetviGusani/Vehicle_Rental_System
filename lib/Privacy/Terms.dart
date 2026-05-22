import 'package:flutter/material.dart';

class TermsConditionsScreen extends StatelessWidget {
  const TermsConditionsScreen({super.key});

  Widget buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Terms & Conditions"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Last Updated: April 2026",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 16),

              buildSection(
                "1. Acceptance of Terms",
                "By using this app, you agree to follow these Terms & Conditions. If you do not agree, please do not use the app.",
              ),

              buildSection(
                "2. Use of the App",
                "You agree to use the app only for lawful purposes. Misuse, fraud, or providing false information may lead to account suspension.",
              ),

              buildSection(
                "3. User Accounts",
                "You are responsible for maintaining your account and ensuring that all provided details are accurate.",
              ),

              buildSection(
                "4. Vehicle Usage Terms",
                "Vehicles must be used responsibly. Rash driving, overloading, illegal use, or misuse is strictly prohibited. Any damage caused will be the user's responsibility.",
              ),

              buildSection(
                "5. Driver Policy",
                "Users must treat drivers respectfully. Misbehavior or unsafe instructions are not allowed. Driver availability depends on booking conditions.",
              ),

              buildSection(
                "6. Fuel Policy",
                "Vehicles are provided with a certain fuel level. Users must return the vehicle with the same fuel level as provided (full-to-full policy unless stated otherwise). If fuel is less at return, additional charges will be applied."
                    "During the journey, users are responsible for refueling as needed. If fuel runs out, users must arrange for refueling or towing at their own cost. We are not liable for any inconvenience caused by fuel shortage."
              ),

              buildSection(
                "7. Bookings & Payments",
                "Bookings depend on availability. Payments must be completed via authorized methods. Extra charges may apply for additional distance, waiting time, fuel shortage, or damages.",
              ),

              buildSection(
                "8. Cancellation & Refunds",
                "Cancellation and refund policies vary depending on the service. Refunds will be processed as per policy.",
              ),

              buildSection(
                "9. Liability & Damages",
                "Users are responsible for any damage during the booking period. We are not liable for indirect damages or service interruptions.",
              ),

              buildSection(
                "10. Third-Party Services",
                "We may use third-party services and are not responsible for their policies.",
              ),

              buildSection(
                "11. Changes to Terms",
                "We may update these Terms anytime. Continued use means acceptance of updated terms.",
              ),

              buildSection(
                "12. Termination",
                "We may suspend or terminate accounts if terms are violated.",
              ),

              buildSection(
                "13. Contact Us",
                "For any queries, contact us at support@yourapp.com",
              ),
            ],
          ),
        ),
      ),
    );
  }
}