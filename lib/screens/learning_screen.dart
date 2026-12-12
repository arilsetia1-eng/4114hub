import 'package:flutter/material.dart';
import '../services/api_service.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({super.key});
  @override State<LearningScreen> createState() => _LearningScreenState();
}
class _LearningScreenState extends State<LearningScreen> {
  final api = ApiService(); List<dynamic> items = []; bool loading = true; String? error;
  @override void initState() { super.initState(); load(); }
  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try { final value = await api.learning(); if (mounted) setState(() => items = value); }
    catch (e) { if (mounted) setState(() => error = e.toString().replaceFirst('Exception: ', '')); }
    finally { if (mounted) setState(() => loading = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Belajar & Mentoring'), actions: [IconButton(onPressed: load, tooltip: 'Muat ulang', icon: const Icon(Icons.refresh))]),
    body: loading ? const Center(child: CircularProgressIndicator()) : error != null
      ? Center(child: Padding(padding: const EdgeInsets.all(26), child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off_outlined, color: Color(0xFFD9B96F), size: 44), const SizedBox(height: 16),
          Text(error!, textAlign: TextAlign.center, style: const TextStyle(height: 1.5, color: Colors.white70)),
          const SizedBox(height: 18), FilledButton(onPressed: load, child: const Text('Coba lagi')),
        ])))
      : items.isEmpty ? RefreshIndicator(onRefresh: load, child: ListView(children: const [SizedBox(height: 180), Padding(padding: EdgeInsets.all(28), child: Text('Belum ada materi belajar yang ditugaskan. Materi yang sudah dipublikasikan dan ditugaskan oleh mentor akan tampil di sini.', textAlign: TextAlign.center, style: TextStyle(height: 1.5, color: Colors.white70)))]))
      : RefreshIndicator(onRefresh: load, child: ListView.builder(padding: const EdgeInsets.all(16), itemCount: items.length, itemBuilder: (context, index) {
          final x = Map<String, dynamic>.from(items[index] as Map);
          final status = (x['progress_status'] ?? 'not_started').toString();
          final body = (x['body'] ?? x['summary'] ?? 'Materi belum memiliki isi.').toString();
          return Card(child: ExpansionTile(
            leading: const Icon(Icons.menu_book_outlined, color: Color(0xFFD9B96F)),
            title: Text(x['title']?.toString() ?? 'Materi'),
            subtitle: Text('${x['stage_code'] ?? 'GENETIC'} · ${x['content_type'] ?? 'Materi'} · ${status.replaceAll('_', ' ')}'),
            children: [Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (x['bible_reference'] != null) Text('Referensi: ${x['bible_reference']}', style: const TextStyle(color: Color(0xFFD9B96F))),
              const SizedBox(height: 8), Text(body, style: const TextStyle(height: 1.5)),
              if (x['due_at'] != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text('Batas waktu: ${x['due_at']}', style: const TextStyle(color: Colors.white60, fontSize: 12))),
            ]))],
          ));
        })),
  );
}
