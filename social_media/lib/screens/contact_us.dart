import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUs extends StatelessWidget {
  const ContactUs({super.key});
  Future<void> _makePhoneCall(String phoneNumber) async {
    final uri = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw 'Could not launch $uri';
    }
  }

  Future<void> _openWhatsApp(String phoneNumber) async {
    final uri = Uri.parse("https://wa.me/$phoneNumber");
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch WhatsApp';
    }
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    const phone = "01114308300";
    const whatsapp = "+201114308300";
    const instagramUrl =
        "https://www.instagram.com/yomna167?igsh=MTYxZzIyeWt5eGZmMg==";
    const facebookUrl =
        "https://www.facebook.com/profile.php?id=100072180559690&mibextid=ZbWKwL";
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 237, 245, 240),
      appBar: AppBar(
        backgroundColor: Color.fromARGB(255, 237, 245, 240),
        title: Text(
          "Contact Us",
          style: TextStyle(
            color: Color.fromARGB(213, 16, 43, 24),
            fontWeight: FontWeight.bold,
            fontSize: 30,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),
            ListTile(
              leading: const Icon(
                Icons.phone,
                color: Color.fromARGB(213, 16, 43, 24),
              ),
              title: Text(
                "Phone: $phone",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () => _makePhoneCall(phone),
            ),
            ListTile(
              leading: const Icon(Icons.phone_android, color: Colors.green),
              title: Text(
                "WhatsApp",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () => _openWhatsApp(whatsapp),
            ),
            ListTile(
              leading: const Icon(
                Icons.camera_alt,
                color: Color.fromARGB(255, 201, 31, 142),
              ),
              title: const Text(
                "Instagram",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              onTap: () => _openUrl(instagramUrl),
            ),
            ListTile(
              leading: const Icon(Icons.facebook, color: Colors.blue),
              title: const Text(
                "Facebook",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              onTap: () => _openUrl(facebookUrl),
            ),
          ],
        ),
      ),
    );
  }
}
