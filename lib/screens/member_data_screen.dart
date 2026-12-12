
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class MemberDataScreen extends StatefulWidget {
  final String title;
  final bool ministry;

  const MemberDataScreen({
    super.key,
    required this.title,
    required this.ministry,
  });

  @override
  State<MemberDataScreen> createState() => _MemberDataScreenState();
}

class _MemberDataScreenState extends State<MemberDataScreen> {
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
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = widget.ministry
          ? await api.ministry()
          : await api.community();

      List<dynamic> data = [];

      if (result is List) {
        data = List<dynamic>.from(result);
      } else if (result is Map) {
        final rawItems = result['items'];
        if (rawItems is List) {
          data = List<dynamic>.from(rawItems);
        }
      }

      if (mounted) {
        setState(() => items = data);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            onPressed: load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          error!,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: load,
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Text(
                          widget.ministry
                              ? 'Belum ada penempatan pelayanan aktif pada akun Anda.'
                              : 'Belum ada komunitas yang terhubung dengan akun Anda.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white70,
                            height: 1.5,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final x = Map<String, dynamic>.from(
                          items[index] as Map,
                        );

                        if (widget.ministry) {
                          return Card(
                            child: ListTile(
                              leading: const Icon(
                                Icons.volunteer_activism,
                                color: Color(0xFFD5B36A),
                              ),
                              title: Text(
                                x['team_name']?.toString() ??
                                    'Tim pelayanan',
                              ),
                              subtitle: Text([
                                x['assignment_role'],
                                x['team_description'],
                                x['start_date'],
                              ]
                                  .where((v) =>
                                      v != null &&
                                      v.toString().isNotEmpty)
                                  .join('\n')),
                            ),
                          );
                        }

                        return Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.groups,
                              color: Color(0xFFD5B36A),
                            ),
                            title: Text(
                              x['name']?.toString() ?? 'Komunitas',
                            ),
                            subtitle: Text([
                              x['community_type'],
                              x['area'],
                              x['leader_name'],
                              x['meeting_schedule'],
                              x['description'],
                            ]
                                .where((v) =>
                                    v != null &&
                                    v.toString().isNotEmpty)
                                .join('\n')),
                          ),
                        );
                      },
                    ),
    );
  }
}
