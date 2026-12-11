import 'package:flutter/material.dart';
import '../services/api_service.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});
  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  final api = ApiService();
  List<dynamic> items = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      final value = await api.learning();
      if (mounted) setState(() => items = value);
    } catch (e) {
      if (mounted) setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String statusLabel(dynamic status) {
    switch (status?.toString()) {
      case 'completed': return 'Selesai';
      case 'in_progress': return 'Sedang dikerjakan';
      default: return 'Belum dimulai';
    }
  }

  Color statusColor(dynamic status) {
    switch (status?.toString()) {
      case 'completed': return Colors.greenAccent;
      case 'in_progress': return const Color(0xFFD5B36A);
      default: return Colors.white60;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Belajar & Mentoring'),
      actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh), tooltip: 'Muat ulang')],
    ),
    body: loading
      ? const Center(child: CircularProgressIndicator())
      : error != null
        ? Center(child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.cloud_off, size: 44, color: Colors.orangeAccent),
              const SizedBox(height: 14),
              Text(error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(onPressed: load, icon: const Icon(Icons.refresh), label: const Text('Coba lagi')),
            ]),
          ))
        : items.isEmpty
          ? RefreshIndicator(
              onRefresh: load,
              child: ListView(physics: const AlwaysScrollableScrollPhysics(), children: const [
                SizedBox(height: 150),
                Padding(
                  padding: EdgeInsets.all(28),
                  child: Text(
                    'Belum ada materi belajar yang ditugaskan kepada Anda. Materi akan muncul setelah mentor atau pengurus menerbitkan dan menjadwalkannya melalui HUB.',
                    textAlign: TextAlign.center,
                    style: TextStyle(height: 1.6, color: Colors.white70),
                  ),
                ),
              ]),
            )
          : RefreshIndicator(
              onRefresh: load,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = Map<String, dynamic>.from(items[index] as Map);
                  final status = item['progress_status'];
                  final body = item['body']?.toString();
                  final summary = item['summary']?.toString();
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ExpansionTile(
                      leading: const Icon(Icons.menu_book, color: Color(0xFFD5B36A)),
                      title: Text(item['title']?.toString() ?? 'Materi'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${item['stage_code'] ?? 'Materi'} · ${item['content_type'] ?? ''}'),
                          const SizedBox(height: 5),
                          Text(statusLabel(status),
                            style: TextStyle(color: statusColor(status), fontWeight: FontWeight.w600)),
                        ],
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if ((item['bible_reference'] ?? '').toString().isNotEmpty) ...[
                                Text('Referensi: ${item['bible_reference']}',
                                  style: const TextStyle(color: Color(0xFFD5B36A), fontWeight: FontWeight.w600)),
                                const SizedBox(height: 10),
                              ],
                              Text(
                                (body != null && body.trim().isNotEmpty)
                                  ? body
                                  : ((summary != null && summary.trim().isNotEmpty) ? summary : 'Belum ada deskripsi.'),
                                style: const TextStyle(height: 1.6),
                              ),
                              if (item['due_at'] != null) ...[
                                const SizedBox(height: 12),
                                Text('Batas waktu: ${item['due_at']}',
                                  style: const TextStyle(color: Colors.white60, fontSize: 12)),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
  );
}
