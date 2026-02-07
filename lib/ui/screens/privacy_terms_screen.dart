import 'package:flutter/material.dart';

class PrivacyTermsScreen extends StatelessWidget {
  const PrivacyTermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Terms', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection('Privacy Policy', 
              'We value your privacy. This application collects minimal data required to function effectively.\n\n'
              '1. **Data Collection**: We collect your email and profile name for authentication purposes only via Google Sign-In or Phone Auth. We do not sell your personal data.\n'
              '2. **Local Storage**: Your product inventory data is stored locally on your device using SQLite. We do not have access to your personal inventory details unless synced with future cloud features.\n'
              '3. **Camera Usage**: The camera is used solely for scanning barcodes or capturing product images. Images are stored locally on your device.\n'
            ),
            const Divider(height: 48),
            _buildSection('Terms & Conditions', 
              'By using this application, you agree to the following terms:\n\n'
              '1. **Usage**: This app is efficient for personal use to track product expiry dates. The developers are not responsible for any expired products consumed despite the alerts.\n'
              '2. **Accuracy**: While we strive for accuracy in barcode scanning and OCR, users should verify the details entered manually.\n'
              '3. **Availability**: We do not guarantee 100% uptime for notification services as they depend on your device settings and operating system restrictions.\n'
            ),
            const SizedBox(height: 32),
            const Center(
              child: Text(
                'Last Updated: Feb 2026',
                style: TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1E293B),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          content,
          style: const TextStyle(
            fontSize: 15,
            color: Color(0xFF475569),
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
