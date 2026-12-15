import 'package:flutter/material.dart';
import '../app_theme.dart';
import 'mentor_chat_screen.dart';

class AvatarModuleScreen extends StatefulWidget {
  final String module;
  const AvatarModuleScreen({super.key, required this.module});
  @override State<AvatarModuleScreen> createState() => _AvatarModuleScreenState();
}

class _AvatarModuleScreenState extends State<AvatarModuleScreen> {
  String mood = 'Baik';
  String channel = 'Tanya / Curhat Anonim';
  String circleFilter = 'Komunitas';
  String spaceFilter = 'Semua';
  String avatarTab = 'Wajah';
  final message = TextEditingController();
  final report = TextEditingController();
  bool anonymous = true;
  bool sentLocally = false;
  @override void dispose(){message.dispose();report.dispose();super.dispose();}

  @override Widget build(BuildContext context) {
    final title = widget.module;
    return Scaffold(appBar: AppBar(title: Text(title), actions:[IconButton(onPressed:()=>setState(()=>sentLocally=false),icon:const Icon(Icons.refresh))]),
      body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(18,12,18,28), children:[
        if (title == 'Buat Avatar') _avatar(),
        if (title == 'My Circle') _circle(),
        if (title == 'My Space') _space(),
        if (title == 'My Mentor') _mentor(),
        if (title == 'Psikologi') _psychology(),
        if (title == 'Kanal Anonim') _anonymous(),
        if (title == 'Daily Pulse') _pulse(),
        if (title == 'Tim Care') _care(),
        if (title == 'My Journey') _journey(),
        if (title == '4114 Academy') _academy(),
        if (title == 'My Impact') _impact(),
        if (title == 'My People') _people(),
      ])));
  }
  Widget _heading(String title,String subtitle)=>Padding(padding:const EdgeInsets.only(bottom:16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900)),const SizedBox(height:5),Text(subtitle,style:const TextStyle(color:Colors.white60,height:1.4))]));
  Widget _card(Widget child)=>Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:geneticSurface,borderRadius:BorderRadius.circular(20),border:Border.all(color:Colors.white10)),child:child);
  Widget _tag(String text)=>Container(padding:const EdgeInsets.symmetric(horizontal:11,vertical:7),decoration:BoxDecoration(color:geneticPurple.withValues(alpha:.22),borderRadius:BorderRadius.circular(30)),child:Text(text,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700)));
  Widget _avatar()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_heading('Buat Avatar Kamu','Bangun representasi dirimu di ruang GENETIC. Kamu dapat mengubahnya kapan saja.'),_card(Column(children:[Container(height:240,width:double.infinity,decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF3B246A),Color(0xFF17233E)]),borderRadius:BorderRadius.circular(18)),child:const Center(child:CircleAvatar(radius:76,backgroundColor:Color(0xFFDDB8F4),child:Icon(Icons.face_3_rounded,size:112,color:Color(0xFF55327B)))),),const SizedBox(height:12),Wrap(spacing:8,children:[for(final x in ['Wajah','Rambut','Pakaian','Aksesori'])ChoiceChip(label:Text(x),selected:avatarTab==x,onSelected:(_)=>setState(()=>avatarTab=x))]),const SizedBox(height:12),Text('Pilih ${avatarTab.toLowerCase()}',style:const TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:10),Wrap(spacing:12,runSpacing:12,children:[for(int i=0;i<8;i++)CircleAvatar(radius:23,backgroundColor:[const Color(0xFFE9C5A5),const Color(0xFF9B6549),const Color(0xFF5A3C35),const Color(0xFFB7836B)][i%4],child:const Icon(Icons.face,color:Colors.white))])])),SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>_notice('Avatar disimpan sebagai pratinjau perangkat. Penyimpanan ke profil HUB memerlukan endpoint avatar.'),child:const Text('Simpan Avatar')))]);
  Widget _circle()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_heading('My Circle','Temukan komunitas, kelompok, dan relasi yang membantumu bertumbuh.'),Wrap(spacing:8,children:[for(final x in ['Komunitas','Grupku','Rekomendasi'])ChoiceChip(label:Text(x),selected:circleFilter==x,onSelected:(_)=>setState(()=>circleFilter=x))]),const SizedBox(height:14),if(circleFilter=='Komunitas')...['Campus Group|128 anggota|groups','Worship & Music|95 anggota|music_note','Sport & Healthy|60 anggota|sports_basketball','Future & Career|109 anggota|work'].map((s)=>_circleTile(s)),if(circleFilter=='Grupku')_card(const Text('Kelompok yang kamu ikuti akan tampil di sini setelah penempatan komunitas tercatat di HUB.',style:TextStyle(color:Colors.white70))),if(circleFilter=='Rekomendasi')...['Kelompok pelayanan','Komunitas keluarga','Komunitas minat dan bakat'].map((s)=>_card(ListTile(leading:const Icon(Icons.groups,color:Color(0xFFC6A2FF)),title:Text(s),subtitle:const Text('Rekomendasi komunitas')))),_tag('Contoh tampilan mockup · bukan data anggota aktual')]);
  Widget _circleTile(String s){final p=s.split('|');return _card(ListTile(contentPadding:EdgeInsets.zero,leading:CircleAvatar(radius:27,backgroundColor:geneticPurple.withValues(alpha:.35),child:const Icon(Icons.groups_rounded,color:Colors.white)),title:Text(p[0],style:const TextStyle(fontWeight:FontWeight.w800)),subtitle:Text(p[1]),trailing:const Icon(Icons.chevron_right)));}
  Widget _space()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_heading('My Space','Ruang aman untuk berbagi cerita, bertanya, dan saling menguatkan.'),Wrap(spacing:7,children:[for(final x in ['Semua','Cerita','Tanya','Doa'])ChoiceChip(label:Text(x),selected:spaceFilter==x,onSelected:(_)=>setState(()=>spaceFilter=x))]),const SizedBox(height:12),_card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Row(children:[CircleAvatar(child:Icon(Icons.person)),SizedBox(width:9),Text('Sky_27',style:TextStyle(fontWeight:FontWeight.bold)),Spacer(),Text('2 jam lalu',style:TextStyle(color:Colors.white54,fontSize:11))]),const SizedBox(height:12),const Text('Lagi banyak pikiran soal masa depan. Ada yang pernah ngerasain hal yang sama?'),const SizedBox(height:12),Container(height:130,decoration:BoxDecoration(borderRadius:BorderRadius.circular(14),gradient:const LinearGradient(colors:[Color(0xFF45366E),Color(0xFFDA9B78)])),child:const Center(child:Icon(Icons.wb_twilight,size:48,color:Colors.white70))),const SizedBox(height:10),const Row(children:[Icon(Icons.favorite,color:geneticPink,size:18),Text(' 68'),SizedBox(width:18),Icon(Icons.mode_comment_outlined,size:18),Text(' 24'),Spacer(),Icon(Icons.bookmark_border)]),const SizedBox(height:10),TextButton(onPressed:()=>_notice('Interaksi sosial akan tersambung ke layanan My Space HUB.'),child:const Text('Beri dukungan'))])),_card(const Text('Anonim · 5 jam lalu\nAku sering merasa kesepian meski punya banyak teman ...',style:TextStyle(height:1.5))),_tag('Konten contoh mockup. Belum dipublikasikan ke komunitas.')]);
  Widget _mentor() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    _heading('My Mentor', 'Pilih teman pendamping virtualmu. GENI dan TICO siap menemani percakapan awal dan menghubungkanmu dengan mentor manusia bila diperlukan.'),
    _mentorChoice('GENI', 'Virtual Mentor · Female', 'Hangat, empatik, dan siap mendengarkan.', const [Color(0xFF8D55D8), Color(0xFFE56AB7)], Icons.favorite_rounded, 'geni'),
    _mentorChoice('TICO', 'Virtual Mentor · Male', 'Bersahabat, suportif, dan membantu menyusun langkah nyata.', const [Color(0xFF2677B8), Color(0xFF64C8D8)], Icons.track_changes_rounded, 'tico'),
    _card(const Text('GENI dan TICO adalah AI virtual, bukan manusia atau psikolog. Untuk kebutuhan profesional atau situasi berisiko, mintalah bantuan Tim Care dan tenaga profesional.', style: TextStyle(color: Colors.white70, height: 1.4, fontSize: 11))),
  ]);

  Widget _mentorChoice(String name, String role, String description, List<Color> colors, IconData icon, String type) => _card(
    InkWell(onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MentorChatScreen(mentorType: type))), borderRadius: BorderRadius.circular(16), child: Row(children: [
      Container(width:62,height:62,decoration:BoxDecoration(shape:BoxShape.circle,gradient:LinearGradient(colors:colors)),child:Icon(icon,color:Colors.white,size:29)),
      const SizedBox(width:12), Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(name,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900)),Text(role,style:const TextStyle(color:Colors.white60,fontSize:10)),const SizedBox(height:4),Text(description,style:const TextStyle(fontSize:11,height:1.3))])),
      const Icon(Icons.chevron_right_rounded,color:Colors.white70)
    ])));

  Widget _psychology()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    _heading('Psikologi','Psychology & Counseling · Pendampingan profesional, aman dan rahasia.'),
    _card(ListTile(leading:const Icon(Icons.calendar_month,color:Color(0xFF8B43E8)),title:const Text('Konsultasi dengan Psikolog'),subtitle:const Text('Pendampingan profesional, aman dan rahasia'),trailing:const Icon(Icons.chevron_right),onTap:()=>_notice('Permintaan konsultasi akan diteruskan ke tim psikologi.'))),
    _card(ListTile(leading:const Icon(Icons.people_alt,color:Color(0xFF8B43E8)),title:const Text('Direktori Psikolog'),subtitle:const Text('Lihat profil, keahlian, dan jadwal konsultasi'),trailing:const Icon(Icons.chevron_right),onTap:()=>_notice('Direktori psikolog belum tersambung ke backend.'))),
    _card(ListTile(leading:const Icon(Icons.event_note,color:Color(0xFF8B43E8)),title:const Text('Jadwal Konsultasi Saya'),subtitle:const Text('Cek dan kelola jadwal konsultasi'),trailing:const Icon(Icons.chevron_right),onTap:()=>_notice('Jadwal konsultasi akan tampil setelah integrasi kalender.'))),
    _card(ListTile(leading:const Icon(Icons.description,color:Color(0xFF8B43E8)),title:const Text('Riwayat Konsultasi'),subtitle:const Text('Catatan dan rekomendasi tindak lanjut'),trailing:const Icon(Icons.chevron_right),onTap:()=>_notice('Riwayat konsultasi belum tersambung ke backend.'))),
    _card(ListTile(leading:const Icon(Icons.fact_check,color:Color(0xFF8B43E8)),title:const Text('Skrining Awal'),subtitle:const Text('Tes kesehatan mental (DASS-42, SRQ-29, dll)'),trailing:const Icon(Icons.chevron_right),onTap:()=>_notice('Skrining memerlukan persetujuan dan modul asesmen terpisah.'))),
    SizedBox(width:double.infinity,child:FilledButton(onPressed:()=>_notice('Permintaan janji konsultasi dicatat setelah layanan psikologi diaktifkan.'),child:const Text('Buat Janji Konsultasi'))),
  ]);

  Widget _anonymous()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_heading('Kanal Anonim & Laporan','Sampaikan pertanyaan, pergumulan, atau laporan keamanan secara terlindungi.'),Wrap(spacing:8,children:[ChoiceChip(label:const Text('Tanya / Curhat Anonim'),selected:channel=='Tanya / Curhat Anonim',onSelected:(_)=>setState(()=>channel='Tanya / Curhat Anonim')),ChoiceChip(label:const Text('Lapor (Keamanan)'),selected:channel=='Lapor (Keamanan)',onSelected:(_)=>setState(()=>channel='Lapor (Keamanan'))]),const SizedBox(height:12),_card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(channel,style:const TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:10),TextField(controller:report,maxLines:5,decoration:const InputDecoration(hintText:'Ceritakan apa yang kamu rasakan atau peristiwa yang ingin dilaporkan...',filled:true)),SwitchListTile(contentPadding:EdgeInsets.zero,value:anonymous,onChanged:(v)=>setState(()=>anonymous=v),title:const Text('Kirim secara anonim'),subtitle:const Text('Identitas hanya dapat diakses petugas berwenang sesuai kebijakan perlindungan.'),),const Text('Kategori',style:TextStyle(fontWeight:FontWeight.bold)),Wrap(spacing:7,runSpacing:7,children:[for(final x in ['Pergumulan Pribadi','Kecemasan / Stres','Relasi & Keluarga','Iman & Kerohanian','Keamanan','Lainnya'])_tag(x)]),const SizedBox(height:12),SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>_notice('Belum dikirim. Kanal ini memerlukan backend aman, SOP respons, dan kontrol akses tim care.'),icon:const Icon(Icons.send),label:const Text('Kirim Secara Aman')))])),const Text('Jangan gunakan kanal ini untuk keadaan yang mengancam nyawa atau membutuhkan pertolongan darurat segera. Hubungi layanan darurat setempat.',style:TextStyle(color:Colors.white54,fontSize:11))]);
  Widget _pulse() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _heading('Daily Pulse', 'Bagaimana keadaanmu hari ini? Tidak ada jawaban yang salah.'),
      _card(Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Pilih kondisi hari ini', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final x in ['Baik', 'Biasa', 'Berat', 'Butuh Dukungan'])
                ChoiceChip(
                  label: Text(x),
                  selected: mood == x,
                  onSelected: (_) => setState(() => mood = x),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Kondisi dipilih: $mood'),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => _notice('Pilihan mood tersimpan sementara di layar ini. Riwayat dan grafik 7 hari perlu endpoint penyimpanan HUB.'),
              child: const Text('Simpan Daily Pulse'),
            ),
          ),
        ],
      )),
      _card(Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Mood Journey · 7 Hari', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          SizedBox(
            height: 115,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (int i = 0; i < 7; i++)
                  Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        width: 23,
                        height: [35, 48, 28, 68, 54, 78, 90][i].toDouble(),
                        decoration: BoxDecoration(
                          color: [geneticPink, geneticPurple, const Color(0xFF4D9DE0)][i % 3],
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        ['S', 'S', 'R', 'K', 'J', 'S', 'M'][i],
                        style: const TextStyle(fontSize: 10, color: Colors.white54),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const Text('Grafik ini contoh visual. Data historis belum tersambung.'),
        ],
      )),
    ],
  );
  Widget _care()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_heading('Tim Care & Respons Darurat','Pendampingan yang menghormati privasi, keselamatan, dan kebutuhan setiap orang.'),_card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[for(final s in ['Tim pendamping pastoral, konselor, psikolog partner, dan mentor terlatih','Menangani laporan dan permintaan bantuan','Respons cepat untuk situasi darurat','Rujukan ke profesional bila diperlukan','Kerahasiaan, keamanan, dan perlindungan pengguna'])Padding(padding:const EdgeInsets.symmetric(vertical:7),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.check_circle,color:Color(0xFF52C58B),size:18),const SizedBox(width:9),Expanded(child:Text(s))]))])),Container(width:double.infinity,padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:const Color(0xFFB52C63),borderRadius:BorderRadius.circular(20)),child:Column(children:[const Icon(Icons.call,size:34),const SizedBox(height:8),const Text('BUTUH BANTUAN SEGERA?',style:TextStyle(fontWeight:FontWeight.w900,fontSize:17)),const Text('Hubungi Tim Care Sekarang'),const SizedBox(height:10),FilledButton(onPressed:()=>_notice('Tombol ini belum melakukan panggilan. Nomor resmi Tim Care perlu ditetapkan oleh administrator.'),style:FilledButton.styleFrom(backgroundColor:Colors.white,foregroundColor:const Color(0xFF9B1E52)),child:const Text('Hubungi Tim Care'))])),const SizedBox(height:12),GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,childAspectRatio:2.6,children:[for(final x in ['Chat Cepat','Konseling Online','Jadwal Konseling','Rujukan Profesional'])Card(color:geneticSurface,child:Center(child:Text(x,textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:12))))])]);
  Widget _journey()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_heading('My Journey','Engagement Journey tanpa tekanan. Ambil langkah sesuai kesiapanmu.'),for(final x in [['OBSERVE','Melihat dan mengenal (boleh hanya membaca)','visibility'],['REACT','Mulai merespons (emoji, komentar singkat)','favorite'],['CONNECT','Mulai berkenalan (ikut diskusi & kegiatan)','groups'],['SHARE','Mulai percaya (berbagi cerita sukarela)','forum'],['CONTRIBUTE','Mulai mengambil bagian (melayani & berkolaborasi)','volunteer_activism']])_card(ListTile(leading:const Icon(Icons.circle,color:Color(0xFFC8A0FF)),title:Text(x[0],style:const TextStyle(fontWeight:FontWeight.w900)),subtitle:Text(x[1]))),_card(Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Arah Pertumbuhan 4114',style:TextStyle(fontWeight:FontWeight.bold)),for(final x in ['DISCOVER · Mengenal Kristus','BELONG · Menjadi bagian keluarga','GROW · Bertumbuh sebagai murid','SERVE · Melayani dengan karunia','REACH · Menjadi berkat'])Padding(padding:const EdgeInsets.symmetric(vertical:7),child:Text(x))]))]);
  Widget _academy()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_heading('4114 Academy','Kelas, pelatihan, dan proses memperlengkapi setiap anggota.'),for(final x in ['Kelas Dasar Pemuridan','Kepemimpinan & Karakter','Pelayanan dan Karunia','Keterampilan Digital & Dampak'])_card(ListTile(leading:const Icon(Icons.school,color:Color(0xFFFFC66D)),title:Text(x),subtitle:const Text('Informasi kelas dan pendaftaran akan mengikuti data HUB'),trailing:const Icon(Icons.chevron_right))),_tag('Katalog contoh desain · belum mengambil kelas aktual dari API')]);
  Widget _impact()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_heading('My Impact','Catat pelayanan, proyek, dan dampak nyata yang kamu kerjakan.'),for(final x in ['Pelayanan Gereja','Proyek Komunitas','Aksi Sosial','Inisiatif & Karya Pribadi'])_card(ListTile(leading:const Icon(Icons.bolt,color:Color(0xFFC5A0FF)),title:Text(x,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:const Text('Portofolio kontribusi dan cerita dampak'),trailing:const Icon(Icons.chevron_right))),SizedBox(width:double.infinity,child:OutlinedButton.icon(onPressed:()=>_notice('Pembuatan proyek memerlukan endpoint My Project di HUB.'),icon:const Icon(Icons.add),label:const Text('Tambah Proyek')))]);
  Widget _people()=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[_heading('My People','Relasi yang sehat, ruang percakapan, doa, dan dukungan berkelanjutan.'),for(final x in ['Percakapan Mentor','Grup Komunitas','Ruang Doa','Teman Perjalanan'])_card(ListTile(leading:const Icon(Icons.chat_bubble_outline,color:geneticPink),title:Text(x),subtitle:const Text('Percakapan akan tampil setelah layanan pesan diaktifkan.')))]);
  void _notice(String text)=>showDialog<void>(context:context,builder:(c)=>AlertDialog(title:const Text('Informasi fitur'),content:Text(text),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Mengerti'))]));
}
