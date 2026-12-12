import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});
  @override State<CommunityScreen> createState() => _CommunityScreenState();
}
class _CommunityScreenState extends State<CommunityScreen> {
  final api = ApiService(); List<dynamic> items = []; bool loading = true; String? error;
  @override void initState() { super.initState(); load(); }
  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try { final result = await api.community(); if (mounted) setState(() => items = result); }
    catch (e) { if (mounted) setState(() => error = e.toString().replaceFirst('Exception: ', '')); }
    finally { if (mounted) setState(() => loading = false); }
  }
  String first(Map<String,dynamic> m, List<String> keys, String fallback) {
    for (final k in keys) { final v=m[k]; if (v != null && v.toString().trim().isNotEmpty) return v.toString(); }
    return fallback;
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Komunitas Saya'), actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh))]),
    body: loading ? const Center(child: CircularProgressIndicator()) : error != null
      ? _StateMessage(message: error!, retry: load)
      : items.isEmpty ? const _StateMessage(message: 'Anda belum terdaftar dalam kelompok komunitas. Silakan hubungi mentor atau pengurus untuk konfirmasi penempatan.')
      : RefreshIndicator(onRefresh: load, child: ListView.builder(padding: const EdgeInsets.all(16), itemCount: items.length, itemBuilder: (context,index) {
        final row=Map<String,dynamic>.from(items[index] as Map);
        final name=first(row,['group_name','name','title','nama_kelompok'],'Kelompok ${row['group_id'] ?? ''}');
        final code=first(row,['group_code','code','kode_kelompok'],'');
        final status=first(row,['membership_status','status'],'active');
        final description=first(row,['description','summary','deskripsi'],'Kelompok komunitas GENETIC 4114');
        return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Icon(Icons.groups, color: Color(0xFFD9B96F), size: 28), const SizedBox(width: 12), Expanded(child: Text(name, style: const TextStyle(fontSize: 18,fontWeight: FontWeight.bold)))]),
          if (code.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 7), child: Text(code, style: const TextStyle(color: Colors.white60))),
          Padding(padding: const EdgeInsets.only(top: 10), child: Text(description, style: const TextStyle(color: Colors.white70))),
          const SizedBox(height: 10), Chip(label: Text(status.toUpperCase()), visualDensity: VisualDensity.compact),
          if (row['assigned_at'] != null) Text('Terdaftar: ${row['assigned_at']}', style: const TextStyle(color: Colors.white54,fontSize: 12)),
        ])));
      })),
  );
}
class _StateMessage extends StatelessWidget {
  final String message; final VoidCallback? retry;
  const _StateMessage({required this.message,this.retry});
  @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Icon(Icons.groups_outlined,color: Color(0xFFD9B96F),size:46), const SizedBox(height:18), Text(message,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white70,height:1.5)),
    if(retry!=null) ...[const SizedBox(height:18),FilledButton(onPressed:retry,child:const Text('Coba lagi'))]
  ])));
}
