import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final api = ApiService();
  Map<String, dynamic>? user;
  String? error;

  @override
  void initState() {
    super.initState();
    api.me().then((value) {
      if (mounted) setState(() => user = value);
    }).catchError((e) {
      if (mounted) setState(() => error = e.toString());
    });
  }

  Widget field(String label, dynamic value) => Card(
    child: ListTile(
      title: Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      subtitle: Text(value?.toString().isNotEmpty == true ? value.toString() : 'Belum tersedia'),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profil Saya')),
    body: user == null
      ? Center(child: error == null ? const CircularProgressIndicator() : Text(error!))
      : ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CircleAvatar(radius: 32, backgroundColor: Color(0xFFD5B36A), child: Icon(Icons.person, color: Color(0xFF081522), size: 34)),
                    const SizedBox(height: 16),
                    Text(user!['name']?.toString() ?? '-', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 5),
                    Text(user!['member_code']?.toString() ?? '-', style: const TextStyle(color: Colors.white60)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            field('Email', user!['email']),
            field('WhatsApp', user!['phone']),
            field('Status keanggotaan', user!['membership_status']),
            field('Tanggal lahir', user!['date_of_birth']),
            const SizedBox(height: 12),
            const Text('Perubahan data profil tetap dilakukan melalui portal HUB untuk menjaga konsistensi data anggota.'),
          ],
        ),
  );
}
