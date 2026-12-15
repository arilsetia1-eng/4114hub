import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../services/api_service.dart';
import 'mentor_chat_screen.dart';
import 'learning_screen.dart';
import 'care_chat_screen.dart';
import 'psychology_screen.dart';
import 'circle_chat_screen.dart';

class AvatarModuleScreen extends StatefulWidget {
  final String module;
  const AvatarModuleScreen({super.key, required this.module});
  @override State<AvatarModuleScreen> createState() => _AvatarModuleScreenState();
}

class _AvatarModuleScreenState extends State<AvatarModuleScreen> {
  final api = ApiService();
  bool loading = true, busy = false;
  String? error;
  List<dynamic> items = [];
  Map<String,dynamic> extra = {};
  String filter = 'all', mood = 'Baik';
  final text = TextEditingController();
  final note = TextEditingController();
  final description = TextEditingController();
  final reportCategory = 'Dukungan pribadi';
  bool anonymous = false;
  String avatarGender='female', avatarSkin='medium', avatarHair='long', avatarOutfit='casual';

  @override void initState(){super.initState();load();}
  @override void dispose(){text.dispose();note.dispose();description.dispose();super.dispose();}
  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try {
      switch(widget.module){
        case 'My Circle': items=await api.circles(); break;
        case 'My Space': items=await api.spaceFeed(type: filter=='all'?null:filter); break;
        case 'Daily Pulse': items=await api.dailyPulseHistory(); break;
        case 'My Impact': items=await api.impactProjects(); break;
        case 'My Journey': extra=await api.memberJourney(); break;
        case 'Buat Avatar': extra=await api.avatarProfile(); avatarGender='${extra['avatar_gender']??avatarGender}';avatarSkin='${extra['avatar_skin']??avatarSkin}';avatarHair='${extra['avatar_hair']??avatarHair}';avatarOutfit='${extra['avatar_outfit']??avatarOutfit}'; break;
        case 'Kanal Anonim': items=await api.careRequests(); break;
        case 'Tim Care': { final u=await api.me(); if(['admin','superadmin','super_admin','manager'].contains('${u['role']}'.toLowerCase())) items=await api.careRequests(); break; }
      }
    } catch(e){error='$e'.replaceFirst('Exception: ','');}
    if(mounted)setState(()=>loading=false);
  }
  void message(String value){if(!mounted)return;ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(value)));}
  Future<void> run(Future<void> Function() action) async {setState(()=>busy=true);try{await action();if(mounted){message('Berhasil disimpan.');await load();}}catch(e){message('$e'.replaceFirst('Exception: ',''));}finally{if(mounted)setState(()=>busy=false);}}
  Future<String?> ask(String heading,String hint,{bool multi=false}) async {final c=TextEditingController();final result=await showDialog<String>(context:context,builder:(ctx)=>AlertDialog(title:Text(heading),content:TextField(controller:c,maxLines:multi?5:1,decoration:InputDecoration(hintText:hint)),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('Batal')),FilledButton(onPressed:()=>Navigator.pop(ctx,c.text.trim()),child:const Text('Simpan'))]));c.dispose();return result;}
  Widget panel(Widget child)=>Container(width:double.infinity,margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:geneticSurface,borderRadius:BorderRadius.circular(18),border:Border.all(color:Colors.white10)),child:child);
  Widget heading(String sub)=>Padding(padding:const EdgeInsets.only(bottom:14),child:Text(sub,style:const TextStyle(color:Colors.white70,height:1.4)));
  Widget actionButton(String label,IconData icon,VoidCallback? onTap)=>SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:busy?null:onTap,icon:Icon(icon),label:Text(label)));

  @override Widget build(BuildContext context){
    final body = switch(widget.module){
      'My Circle'=>_circle(), 'My Space'=>_space(), 'Daily Pulse'=>_pulse(), 'Tim Care'=>_care(), 'Kanal Anonim'=>_anonymous(), 'My Journey'=>_journey(), '4114 Academy'=>_academy(), 'My Impact'=>_impact(), 'Buat Avatar'=>_avatar(), 'My Mentor'=>_mentor(), 'My People'=>_people(), _=>_empty()
    };
    return Scaffold(appBar:AppBar(title:Text(widget.module),actions:[IconButton(onPressed:load,icon:const Icon(Icons.refresh))]),body:SafeArea(child:loading?const Center(child:CircularProgressIndicator()):error!=null?Center(child:Padding(padding:const EdgeInsets.all(24),child:Column(mainAxisSize:MainAxisSize.min,children:[Text(error!,textAlign:TextAlign.center),const SizedBox(height:12),FilledButton(onPressed:load,child:const Text('Coba lagi'))]))):RefreshIndicator(onRefresh:load,child:ListView(padding:const EdgeInsets.all(16),children:[body]))));
  }
  Widget _circle()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('Buat Circle sendiri, undang anggota lain, dan bertumbuh bersama. Superadmin dapat melakukan monitoring sesuai kebijakan komunitas.'),actionButton('Buat Circle Baru',Icons.add,()async{final n=await ask('Nama Circle','Contoh: Gen Z Connect');if(n==null||n.isEmpty)return;final d=await ask('Deskripsi','Tujuan dan aturan singkat Circle',multi:true)??'';await run(()=>api.createCircle(name:n,description:d,visibility:'public'));}),const SizedBox(height:12),if(items.isEmpty)panel(const Text('Belum ada Circle. Buat Circle pertama atau muat ulang.')),...items.map((raw){final x=Map<String,dynamic>.from(raw as Map);return panel(ListTile(contentPadding:EdgeInsets.zero,leading:const CircleAvatar(child:Icon(Icons.groups)),title:Text('${x['name']??'Circle'}',style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('${x['member_count']??0} anggota · ${x['visibility']??''} · ${x['membership_status']??'Belum bergabung'}'),trailing:TextButton(onPressed:()=>run(()=>api.joinCircle(int.parse('${x['id']}'))),child:Text(x['membership_status']=='active'?'Anggota':'Gabung')), onTap: x['membership_status']=='active'?()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>CircleChatScreen(circleId:int.parse('${x['id']}'),name:'${x['name']??'Circle'}'))):null));})]);
  Widget _space() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      heading('Berbagi cerita, pertanyaan, dan doa. Postingan disimpan di HUB.'),
      Wrap(
        spacing: 6,
        children: [
          for (final f in ['all', 'story', 'question', 'prayer'])
            ChoiceChip(
              label: Text({'all': 'Semua', 'story': 'Cerita', 'question': 'Tanya', 'prayer': 'Doa'}[f]!),
              selected: filter == f,
              onSelected: (_) {
                setState(() => filter = f);
                load();
              },
            ),
        ],
      ),
      panel(
        Column(
          children: [
            TextField(
              controller: text,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Apa yang ingin kamu bagikan?',
                border: OutlineInputBorder(),
              ),
            ),
            SwitchListTile(
              value: anonymous,
              onChanged: (v) => setState(() => anonymous = v),
              title: const Text('Posting anonim'),
            ),
            actionButton('Terbitkan', Icons.send, () async {
              if (text.text.trim().isEmpty) return;
              await run(() => api.createSpacePost(
                body: text.text.trim(),
                type: filter == 'all' ? 'story' : filter,
                anonymous: anonymous,
              ));
              text.clear();
            }),
          ],
        ),
      ),
      if (items.isEmpty)
        panel(const Text('Belum ada kiriman. Jadilah yang pertama berbagi.')),
      ...items.map((raw) {
        final x = Map<String, dynamic>.from(raw as Map);
        return panel(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "${x['display_name'] ?? 'Anggota'} · ${x['post_type'] ?? 'cerita'}",
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Text('${x['body'] ?? ''}'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    '${x['reaction_count'] ?? 0} dukungan',
                    style: const TextStyle(color: Colors.white54),
                  ),
                  TextButton(
                    onPressed: () => run(() => api.reactSpacePost(int.parse('${x['id']}'))),
                    child: Text(x['reacted_by_me'] == true ? 'Didukung' : 'Dukung'),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () async {
                      final comment = await ask('Tulis komentar', 'Komentar...');
                      if (comment != null && comment.isNotEmpty) {
                        await run(() => api.commentSpacePost(int.parse('${x['id']}'), comment));
                      }
                    },
                    child: const Text('Komentar'),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    ],
  );
  Widget _pulse()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('Catat keadaanmu hari ini. Riwayat tersimpan dan hanya dapat diakses sesuai kebijakan privasi.'),panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Bagaimana keadaanmu hari ini?',style:TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:12),Wrap(spacing:6,children:[for(final m in ['Baik','Biasa','Berat','Butuh Dukungan'])ChoiceChip(label:Text(m),selected:mood==m,onSelected:(_)=>setState(()=>mood=m))]),TextField(controller:note,maxLines:2,decoration:const InputDecoration(hintText:'Catatan (opsional)')),const SizedBox(height:12),actionButton('Simpan Daily Pulse',Icons.favorite,()=>run(()=>api.saveDailyPulse(mood:mood,note:note.text.trim())))])),const Text('Riwayat 7 hari',style:TextStyle(fontWeight:FontWeight.bold)),...items.map((raw){final x=Map<String,dynamic>.from(raw as Map);return panel(ListTile(leading:const Icon(Icons.mood),title:Text('${x['mood']??''}'),subtitle:Text('${x['note']??''}'),trailing:Text('${x['created_at']??''}',style:const TextStyle(fontSize:10))));})]);
  Widget _care()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('AI Care adalah pendamping awal 24/7, bukan pengganti psikolog atau petugas darurat.'),panel(ListTile(leading:const CircleAvatar(child:Icon(Icons.support_agent)),title:const Text('AI Care GENETIC'),subtitle:const Text('Percakapan pribadi dengan eskalasi ke Tim Care untuk risiko tinggi.'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const CareChatScreen())))),panel(const Text('Jika kamu berada dalam bahaya langsung, hubungi orang tepercaya dan layanan darurat setempat. Jangan menunggu respons AI.')),if(items.isNotEmpty)const Padding(padding:EdgeInsets.only(top:10,bottom:8),child:Text('Antrean tindak lanjut Tim Care',style:TextStyle(fontWeight:FontWeight.bold))),...items.map((raw){final x=Map<String,dynamic>.from(raw as Map);return panel(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('${x['category']??'Permintaan'} · ${x['urgency']??''}',style:const TextStyle(fontWeight:FontWeight.bold)),Text('${x['description']??''}'),Text('Status: ${x['status']??'open'}'),Wrap(children:[for(final st in ['assigned','in_progress','closed','referred'])TextButton(onPressed:()=>run(()=>api.updateCareRequest(int.parse('${x['id']}'),st)),child:Text(st))]) ]));})]);
  Widget _anonymous()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('Kirim permintaan dukungan. Untuk keselamatan, identitas tetap dapat diakses petugas berwenang bila diperlukan.'),panel(Column(children:[TextField(controller:description,maxLines:4,decoration:const InputDecoration(hintText:'Ceritakan kebutuhan bantuan...',border:OutlineInputBorder())),SwitchListTile(value:anonymous,onChanged:(v)=>setState(()=>anonymous=v),title:const Text('Ajukan secara anonim')),actionButton('Kirim Permintaan',Icons.send,()=>run(()async{await api.submitCareRequest(category:reportCategory,description:description.text.trim(),anonymous:anonymous,urgency:'normal');description.clear();}))])),...items.map((raw){final x=Map<String,dynamic>.from(raw as Map);return panel(ListTile(title:Text('${x['category']??'Permintaan'}'),subtitle:Text('Status: ${x['status']??'open'}'),trailing:Text('${x['urgency']??''}')));})]);
  Widget _journey()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('Perjalanan pertumbuhan berdasarkan aktivitas nyata yang tercatat di HUB.'),panel(Wrap(spacing:12,runSpacing:12,children:[for(final e in (extra['counts'] as Map? ?? {}).entries)Chip(label:Text('${e.key}: ${e.value}'))])),...(extra['stages'] as List? ?? []).map((raw){final x=Map<String,dynamic>.from(raw as Map);return panel(ListTile(leading:Icon(x['done']==true?Icons.check_circle:Icons.radio_button_unchecked,color:x['done']==true?Colors.green:Colors.deepPurpleAccent),title:Text('${x['code']??''}',style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text('${x['label']??''}')));})]);
  Widget _academy()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('Kelas dan materi yang ditugaskan melalui GENETIC 4114 HUB.'),panel(ListTile(leading:const Icon(Icons.school),title:const Text('Buka Kelas Saya'),subtitle:const Text('Lihat materi dan penugasan yang tersedia'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const LearningScreen()))))]);
  Widget _impact()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[heading('Catat proyek, pelayanan, dan dampak nyata yang kamu kerjakan.'),actionButton('Tambah Proyek',Icons.add,()async{final t=await ask('Nama proyek','Judul proyek');if(t==null||t.isEmpty)return;final d=await ask('Deskripsi','Jelaskan kegiatan dan dampak',multi:true);if(d==null||d.isEmpty)return;await run(()=>api.createImpactProject(title:t,description:d));}),const SizedBox(height:10),if(items.isEmpty)panel(const Text('Belum ada proyek dampak yang dicatat.')),...items.map((raw){final x=Map<String,dynamic>.from(raw as Map);return panel(ListTile(leading:const Icon(Icons.bolt),title:Text('${x['title']??''}'),subtitle:Text('${x['description']??''}'),trailing:Chip(label:Text('${x['status']??'submitted'}'))));})]);
  Widget _avatar() {
    final skin = switch (avatarSkin) { 'light' => const Color(0xFFF5D5BD), 'tan' => const Color(0xFFC98E65), 'dark' => const Color(0xFF70452F), _ => const Color(0xFFE5B58F) };
    final face = avatarGender == 'male' ? Icons.face_6 : avatarGender == 'female' ? Icons.face_3 : Icons.face;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      heading('Atur avatar profilmu. Pilihan disimpan ke akun anggota.'),
      panel(Column(children: [
        CircleAvatar(radius: 48, backgroundColor: skin, child: Icon(face, size: 66, color: const Color(0xFF482477))),
        if (avatarHair == 'hijab') const Text('Hijab'),
        DropdownButtonFormField<String>(initialValue: avatarGender, decoration: const InputDecoration(labelText: 'Avatar'), items: const [DropdownMenuItem(value: 'female', child: Text('Perempuan')), DropdownMenuItem(value: 'male', child: Text('Laki-laki')), DropdownMenuItem(value: 'neutral', child: Text('Netral'))], onChanged: (v) => setState(() => avatarGender = v ?? 'female')),
        DropdownButtonFormField<String>(initialValue: avatarSkin, decoration: const InputDecoration(labelText: 'Warna kulit'), items: const [DropdownMenuItem(value: 'light', child: Text('Terang')), DropdownMenuItem(value: 'medium', child: Text('Sedang')), DropdownMenuItem(value: 'tan', child: Text('Sawo matang')), DropdownMenuItem(value: 'dark', child: Text('Gelap'))], onChanged: (v) => setState(() => avatarSkin = v ?? 'medium')),
        DropdownButtonFormField<String>(initialValue: avatarHair, decoration: const InputDecoration(labelText: 'Rambut / penutup kepala'), items: const [DropdownMenuItem(value: 'default', child: Text('Default')), DropdownMenuItem(value: 'short', child: Text('Pendek')), DropdownMenuItem(value: 'long', child: Text('Panjang')), DropdownMenuItem(value: 'curly', child: Text('Keriting')), DropdownMenuItem(value: 'hijab', child: Text('Hijab'))], onChanged: (v) => setState(() => avatarHair = v ?? 'long')),
        DropdownButtonFormField<String>(initialValue: avatarOutfit, decoration: const InputDecoration(labelText: 'Pakaian'), items: const [DropdownMenuItem(value: 'default', child: Text('Default')), DropdownMenuItem(value: 'casual', child: Text('Kasual')), DropdownMenuItem(value: 'formal', child: Text('Formal')), DropdownMenuItem(value: 'ministry', child: Text('Pelayanan'))], onChanged: (v) => setState(() => avatarOutfit = v ?? 'casual')),
        const SizedBox(height: 12), actionButton('Simpan Avatar', Icons.save, () => run(() => api.saveAvatarProfile({'avatar_style': '3d', 'avatar_gender': avatarGender, 'avatar_skin': avatarSkin, 'avatar_hair': avatarHair, 'avatar_outfit': avatarOutfit}))),
      ])),
    ]);
  }
  Widget _mentor() => Column(children: [
    panel(ListTile(leading: const CircleAvatar(child: Text('G')), title: const Text('GENI'), subtitle: const Text('Pendamping pribadi & emosi'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MentorChatScreen(mentorType: 'geni'))))),
    panel(ListTile(leading: const CircleAvatar(child: Text('T')), title: const Text('TICO'), subtitle: const Text('Pendamping pertumbuhan & aksi nyata'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MentorChatScreen(mentorType: 'tico'))))),
    panel(ListTile(leading: const Icon(Icons.psychology), title: const Text('Psikologi profesional'), subtitle: const Text('Direktori dan konsultasi psikolog'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PsychologyScreen())))),
  ]);
  Widget _people() => Column(children: [
    panel(ListTile(leading: const Icon(Icons.chat), title: const Text('Chat GENI'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MentorChatScreen(mentorType: 'geni'))))),
    panel(ListTile(leading: const Icon(Icons.chat_bubble), title: const Text('Chat TICO'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MentorChatScreen(mentorType: 'tico'))))),
  ]);
  Widget _empty()=>heading('Modul sedang disiapkan.');
}
