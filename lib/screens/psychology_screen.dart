import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../app_theme.dart';

class PsychologyScreen extends StatefulWidget {
  const PsychologyScreen({super.key});
  @override
  State<PsychologyScreen> createState() => _PsychologyScreenState();
}

class _PsychologyScreenState extends State<PsychologyScreen> {
  final api = ApiService();
  List<dynamic> items = [];
  bool loading = true;
  bool isAdmin = false;
  String? error;

  @override
  void initState() { super.initState(); load(); }

  Future<void> load() async {
    setState(() => loading = true);
    try {
      final user = await api.me();
      isAdmin = ['admin', 'superadmin', 'super_admin', 'manager'].contains('${user['role']}'.toLowerCase());
      items = isAdmin ? await api.psychologistAdminList() : await api.psychologists();
      if (mounted) setState(() => error = null);
    } catch (e) {
      error = '$e';
    }
    if (mounted) setState(() => loading = false);
  }

  Future<String?> ask(String heading, String hint) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(heading),
        content: TextField(controller: controller, decoration: InputDecoration(hintText: hint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Simpan')),
        ],
      ),
    );
    controller.dispose();
    return result;
  }

  Future<void> addPsychologist() async {
    final name = await ask('Nama psikolog', 'Nama lengkap');
    if (name == null || name.isEmpty) return;
    final specialty = await ask('Spesialisasi', 'Contoh: dewasa, keluarga, remaja');
    if (specialty == null || specialty.isEmpty) return;
    final credentials = await ask('Kredensial', 'Pendidikan/profesi dan STR/SIPP');
    if (credentials == null || credentials.isEmpty) return;
    final license = await ask('Nomor izin', 'Nomor STR/SIPP');
    if (license == null || license.isEmpty) return;
    try {
      await api.addPsychologist(displayName: name, specialties: specialty, credentials: credentials, licenseNumber: license);
      await load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> verifyPsychologist(int id, bool verified) async {
    try { await api.verifyPsychologist(id, verified); await load(); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e'))); }
  }

  Future<void> showBookings() async {
    try {
      final rows = await api.psychologistBookings();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Riwayat Konsultasi'),
          content: SizedBox(
            width: 320,
            child: rows.isEmpty
                ? const Text('Belum ada permintaan konsultasi.')
                : ListView(
                    shrinkWrap: true,
                    children: rows.map((row) {
                      final item = Map<String, dynamic>.from(row as Map);
                      return ListTile(
                        title: Text('${item['display_name'] ?? 'Psikolog'}'),
                        subtitle: Text('${item['preferred_at'] ?? ''} · ${item['status'] ?? ''}'),
                      );
                    }).toList(),
                  ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Tutup'))],
        ),
      );
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  Future<void> book(Map<String, dynamic> psychologist) async {
    final preferredAt = await ask('Waktu konsultasi', 'YYYY-MM-DD HH:MM');
    if (preferredAt == null || preferredAt.isEmpty) return;
    final reason = await ask('Tujuan konsultasi', 'Ringkasan singkat (opsional)') ?? '';
    try {
      await api.bookPsychologist(
        psychologistId: int.parse('${psychologist['id']}'),
        preferredAt: preferredAt,
        mode: 'online',
        reason: reason,
      );
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Permintaan konsultasi terkirim.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Psikologi & Konseling'),
        actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh))],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(onPressed: addPsychologist, icon: const Icon(Icons.person_add), label: const Text('Tambah psikolog'))
          : null,
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text(error!))
              : RefreshIndicator(
                  onRefresh: load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: geneticSurface, borderRadius: BorderRadius.circular(16)),
                        child: Text(
                          isAdmin
                              ? 'Direktori admin: data baru berstatus pending. Periksa dokumen kredensial dan nomor izin sebelum verifikasi.'
                              : 'Konsultasi profesional hanya ditampilkan setelah profil dan izin diverifikasi.',
                          style: const TextStyle(height: 1.4),
                        ),
                      ),
                      if (!isAdmin)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(onPressed: showBookings, icon: const Icon(Icons.history), label: const Text('Riwayat konsultasi')),
                        ),
                      const SizedBox(height: 12),
                      if (items.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(28),
                          child: Text('Belum ada psikolog terverifikasi di direktori.', textAlign: TextAlign.center),
                        ),
                      ...items.map((raw) {
                        final p = Map<String, dynamic>.from(raw as Map);
                        final verified = p['verified_at'] != null;
                        return Card(
                          color: geneticSurface,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  const CircleAvatar(child: Icon(Icons.psychology)),
                                  const SizedBox(width: 10),
                                  Expanded(child: Text('${p['display_name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                                  if (isAdmin) Chip(label: Text('${p['status'] ?? 'pending'}')),
                                ]),
                                const SizedBox(height: 8),
                                Text('${p['credentials'] ?? ''} · ${p['specialties'] ?? ''}'),
                                if (p['bio'] != null) Text('${p['bio']}'),
                                if (isAdmin)
                                  Row(children: [
                                    Expanded(child: Text('Izin: ${p['license_number'] ?? '-'}')),
                                    TextButton(onPressed: () => verifyPsychologist(int.parse('${p['id']}'), !verified), child: Text(verified ? 'Cabut verifikasi' : 'Verifikasi')),
                                  ])
                                else
                                  Align(alignment: Alignment.centerRight, child: FilledButton(onPressed: () => book(p), child: const Text('Buat janji konsultasi'))),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
    );
  }
}
