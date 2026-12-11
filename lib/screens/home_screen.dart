import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'learning_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final api = ApiService();
  Map<String, dynamic>? user;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    setState(() { loading = true; error = null; });
    try {
      final value = await api.me();
      if (!mounted) return;
      setState(() => user = value);
    } catch (e) {
      if (mounted) setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> signOut() async {
    await api.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }


  @override
  Widget build(BuildContext context) {
    final name = user?['name']?.toString() ?? 'Anggota GENETIC';
    final code = user?['member_code']?.toString() ?? '-';

    return Scaffold(
      appBar: AppBar(
        title: const Text('GENETIC 4114 Movement'),
        actions: [IconButton(onPressed: signOut, tooltip: 'Keluar', icon: const Icon(Icons.logout))],
      ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF173A55), Color(0xFF102337)]),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0x44D5B36A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('YOUR GROWTH JOURNEY', style: TextStyle(color: Color(0xFFD5B36A), fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text('Halo, $name', style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text('Member ID  $code', style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 18),
                  const Text('Bertumbuh bersama. Dipersiapkan untuk menjadi berkat.', style: TextStyle(height: 1.5, color: Colors.white70)),
                ],
              ),
            ),
            if (loading) const Padding(padding: EdgeInsets.all(22), child: Center(child: CircularProgressIndicator())),
            if (error != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.warning_amber, color: Colors.orange),
                  title: const Text('Data belum dapat dimuat'),
                  subtitle: Text(error!),
                  trailing: IconButton(onPressed: refresh, icon: const Icon(Icons.refresh)),
                ),
              ),
            const SizedBox(height: 20),
            const Text('Perjalanan Saya', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.18,
              children: [
                _Tile(icon: Icons.person_outline, title: 'Profil Saya', subtitle: 'Identitas anggota', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()))),
                _Tile(icon: Icons.menu_book_outlined, title: 'Belajar & Mentoring', subtitle: 'Materi dan progres', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LearningScreen()))),
                _Tile(icon: Icons.school_outlined, title: '4114 Academy', subtitle: 'Kelas dan pembelajaran', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LearningScreen()))),
                _Tile(icon: Icons.groups_outlined, title: 'Komunitas Saya', subtitle: 'Kelompok dan relasi', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _ModuleInfoScreen(title: 'Komunitas Saya', description: 'Informasi komunitas dan kelompok Anda dikelola melalui HUB. Integrasi daftar kelompok ke aplikasi mobile memerlukan endpoint komunitas khusus.')))),
                _Tile(icon: Icons.volunteer_activism_outlined, title: 'Pelayanan', subtitle: 'Panggilan dan tim', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const _ModuleInfoScreen(title: 'Pelayanan', description: 'Data tim pelayanan dan jadwal pelayanan belum disediakan oleh API mobile saat ini.')))),
                _Tile(icon: Icons.trending_up, title: 'Progres Pertumbuhan', subtitle: 'Langkah perjalanan 4114', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LearningScreen()))),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('Arah Pertumbuhan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    SizedBox(height: 14),
                    _Stage(label: 'DISCOVER', caption: 'Mengenal Kristus'),
                    _Stage(label: 'BELONG', caption: 'Menjadi bagian keluarga'),
                    _Stage(label: 'GROW', caption: 'Bertumbuh sebagai murid'),
                    _Stage(label: 'SERVE', caption: 'Melayani dengan karunia'),
                    _Stage(label: 'REACH & MULTIPLY', caption: 'Menjadi berkat dan memuridkan'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Center(child: Text('GENETIC 4114 HUB · GBI JAGAKARSA', style: TextStyle(color: Colors.white38, fontSize: 10, letterSpacing: 1.1))),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _Tile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: const Color(0xFFD5B36A), size: 27),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 11)),
            ]),
          ],
        ),
      ),
    ),
  );
}

class _Stage extends StatelessWidget {
  final String label;
  final String caption;
  const _Stage({required this.label, required this.caption});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [
      const Icon(Icons.circle, size: 8, color: Color(0xFFD5B36A)),
      const SizedBox(width: 10),
      SizedBox(width: 142, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))),
      Expanded(child: Text(caption, style: const TextStyle(color: Colors.white60, fontSize: 12))),
    ]),
  );
}


class _ModuleInfoScreen extends StatelessWidget {
  final String title;
  final String description;
  const _ModuleInfoScreen({required this.title, required this.description});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.info_outline, size: 52, color: Color(0xFFD5B36A)),
            const SizedBox(height: 18),
            Text(title, textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(description, textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, height: 1.6)),
          ],
        ),
      ),
    ),
  );
}
