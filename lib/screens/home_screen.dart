import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../services/api_service.dart';
import 'community_screen.dart';
import 'learning_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';
import 'avatar_modules_screen.dart';
import 'psychology_screen.dart';

class HomeScreen extends StatefulWidget { const HomeScreen({super.key}); @override State<HomeScreen> createState()=>_HomeScreenState(); }
class _HomeScreenState extends State<HomeScreen> {
 final api=ApiService(); Map<String,dynamic>? user; bool loading=true; String? error; int tab=0; String mood='';
 @override void initState(){super.initState();refresh();}
 Future<void> refresh() async {setState((){loading=true;error=null;});try{final u=await api.me();if(mounted)setState(()=>user=u);}catch(e){if(mounted)setState(()=>error=e.toString().replaceFirst('Exception: ',''));}finally{if(mounted)setState(()=>loading=false);}}
 Future<void> signOut() async {await api.logout();if(!mounted)return;Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder:(_)=>const LoginScreen()),(_)=>false);}
 void open(String name)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AvatarModuleScreen(module:name)));
 Future<void> saveMood(String value) async { setState(()=>mood=value); try { await api.saveDailyPulse(mood:value); if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Daily Pulse tersimpan.'))); } catch(e) { if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('$e'))); } }
 void openTab(int i){setState(()=>tab=i);if(i==1){Navigator.push(context,MaterialPageRoute(builder:(_)=>const CommunityScreen()));}else if(i==2){Navigator.push(context,MaterialPageRoute(builder:(_)=>const LearningScreen()));}else if(i==3){open('My People');}else if(i==4){Navigator.push(context,MaterialPageRoute(builder:(_)=>const ProfileScreen()));}}
 @override Widget build(BuildContext context){final name=(user?['name']??'Teman GENETIC').toString();final first=name.trim().isEmpty?'Teman':name.trim().split(' ').first;final code=(user?['member_code']??'').toString();
 return Scaffold(backgroundColor:geneticInk,body:SafeArea(child:RefreshIndicator(onRefresh:refresh,color:geneticPink,child:CustomScrollView(slivers:[
 SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.fromLTRB(18,10,18,12),child:Row(children:[Container(width:43,height:43,decoration:const BoxDecoration(shape:BoxShape.circle,gradient:LinearGradient(colors:[Color(0xFF35C7E8),Color(0xFF9B4DE8),Color(0xFFE65CA8)])),child:const Icon(Icons.auto_awesome,color:Colors.white,size:27)),const SizedBox(width:10),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('GENETIC',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900,letterSpacing:.5)),Text('Digital Community & Discipleship',style:TextStyle(fontSize:10,color:Colors.white60))])),IconButton(onPressed:()=>open('Buat Avatar'),icon:const Icon(Icons.face_retouching_natural),tooltip:'Avatar'),IconButton(onPressed:signOut,icon:const Icon(Icons.logout_rounded),tooltip:'Keluar')]))),
 SliverToBoxAdapter(
   child: Padding(
     padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
     child: Container(
       padding: const EdgeInsets.all(18),
       decoration: BoxDecoration(
         gradient: const LinearGradient(
           begin: Alignment.topLeft,
           end: Alignment.bottomRight,
           colors: [Color(0xFF5932A8), Color(0xFF251746), Color(0xFF17223C)],
         ),
         borderRadius: BorderRadius.circular(27),
         border: Border.all(color: Colors.white12),
       ),
       child: Row(
         children: [
           Expanded(
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 const Text(
                   'YOUR GROWTH JOURNEY',
                   style: TextStyle(color: Color(0xFFE9B8FF), fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w800),
                 ),
                 const SizedBox(height: 10),
                 Text('Hai, $first! 👋', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                 const SizedBox(height: 4),
                 Text(
                   code.isEmpty ? 'Senang kamu ada di sini' : 'Member ID  $code',
                   style: const TextStyle(color: Colors.white70, fontSize: 11),
                 ),
                 const SizedBox(height: 12),
                 const Text(
                   'Ruang aman untuk terhubung, bercerita, bertumbuh, dan tidak sendirian.',
                   style: TextStyle(color: Colors.white70, height: 1.4, fontSize: 12),
                 ),
               ],
             ),
           ),
           const SizedBox(width: 12),
           InkWell(
             onTap: () => open('Buat Avatar'),
             child: Container(
               width: 88,
               height: 112,
               decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(22)),
               child: const Column(
                 mainAxisAlignment: MainAxisAlignment.center,
                 children: [
                   CircleAvatar(
                     radius: 29,
                     backgroundColor: Color(0xFFDBB6F5),
                     child: Icon(Icons.face_3_rounded, color: Color(0xFF482477), size: 38),
                   ),
                   SizedBox(height: 8),
                   Text('Buat Avatar', style: TextStyle(fontSize: 9, color: Colors.white70)),
                 ],
               ),
             ),
           ),
         ],
       ),
     ),
   ),
 ),
 SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.fromLTRB(18,0,18,9),child:Row(children:[const Expanded(child:Text('Hai, bagaimana keadaanmu hari ini?',style:TextStyle(fontSize:16,fontWeight:FontWeight.w800))),TextButton(onPressed:refresh,child:const Text('Refresh'))]))),
 SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.symmetric(horizontal:16),child:Row(children:[_Mood(icon:'😊',label:'Baik',color:const Color(0xFF55C88B),selected:mood=='Baik',tap:()=>saveMood('Baik')),_Mood(icon:'😐',label:'Biasa',color:const Color(0xFFF3B64C),selected:mood=='Biasa',tap:()=>saveMood('Biasa')),_Mood(icon:'😟',label:'Berat',color:const Color(0xFF69A8F4),selected:mood=='Berat',tap:()=>saveMood('Berat')),_Mood(icon:'🙏',label:'Butuh dukungan',color:geneticPink,selected:mood=='Butuh Dukungan',tap:()=>open('Tim Care'))]))),
 const SliverToBoxAdapter(child: Padding(padding: EdgeInsets.fromLTRB(18,20,18,10), child: Text('Ruang GENETIC', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)))),
 SliverPadding(padding:const EdgeInsets.symmetric(horizontal:15),sliver:SliverGrid(delegate:SliverChildListDelegate([
 _Tile(icon:Icons.groups_rounded,title:'My Circle',subtitle:'Komunitas & persahabatan',color:const Color(0xFF9C68F5),tap:()=>open('My Circle')),
 _Tile(icon:Icons.favorite_rounded,title:'My Mentor',subtitle:'Pendampingan pribadi',color:geneticPink,tap:()=>open('My Mentor')),
 _Tile(icon:Icons.auto_stories_rounded,title:'My Journey',subtitle:'Renungan & tantangan',color:const Color(0xFF35B99B),tap:()=>open('My Journey')),
 _Tile(icon:Icons.school_rounded,title:'4114 Academy',subtitle:'Kelas & pelatihan',color:const Color(0xFFFFB347),tap:()=>open('4114 Academy')),
 _Tile(icon:Icons.bolt_rounded,title:'My Impact',subtitle:'Pelayanan & proyek nyata',color:const Color(0xFFB17BF2),tap:()=>open('My Impact')),
 _Tile(icon:Icons.forum_rounded,title:'My Space',subtitle:'Ruang aman bercerita',color:const Color(0xFF4BA8E8),tap:()=>open('My Space')),
 _Tile(icon:Icons.masks_rounded,title:'Kanal Anonim',subtitle:'Tanya, curhat, atau lapor',color:const Color(0xFF9B72ED),tap:()=>open('Kanal Anonim')),
 _Tile(icon:Icons.insights_rounded,title:'Daily Pulse',subtitle:'Mood & dukungan harian',color:const Color(0xFFE85DAB),tap:()=>open('Daily Pulse')),
 _Tile(icon:Icons.health_and_safety_rounded,title:'Tim Care',subtitle:'Bantuan & perlindungan',color:const Color(0xFFFF6688),tap:()=>open('Tim Care')),
 _Tile(icon:Icons.psychology_alt_rounded,title:'Psikologi',subtitle:'Konseling profesional',color:const Color(0xFFB17BF2),tap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const PsychologyScreen()))),
 _Tile(icon:Icons.people_alt_rounded,title:'My People',subtitle:'Chat, doa & relasi',color:const Color(0xFF4BA8E8),tap:()=>open('My People')),
 ]),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,mainAxisSpacing:10,crossAxisSpacing:10,childAspectRatio:1.28))),
 SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.fromLTRB(16,18,16,10),child:Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:geneticSurface,borderRadius:BorderRadius.circular(22)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Engagement Journey · Tanpa Tekanan',style:TextStyle(fontWeight:FontWeight.w900,fontSize:16)),const SizedBox(height:8),const Text('Keterlibatan fleksibel, aman, dan sesuai kesiapan setiap anggota.',style:TextStyle(color:Colors.white60,fontSize:11)),const SizedBox(height:14),for(final s in [['OBSERVE','Melihat & mengenal'],['REACT','Mulai merespons'],['CONNECT','Mulai berkenalan'],['SHARE','Berbagi cerita sukarela'],['CONTRIBUTE','Melayani & berkolaborasi']])Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Row(children:[const Icon(Icons.circle,size:9,color:Color(0xFFC7A4FF)),const SizedBox(width:10),SizedBox(width:105,child:Text(s[0],style:const TextStyle(fontWeight:FontWeight.w900,fontSize:10,color:Color(0xFFC7A4FF)))),Expanded(child:Text(s[1],style:const TextStyle(fontSize:11,color:Colors.white70)))]))])))),
 SliverToBoxAdapter(child:Padding(padding:const EdgeInsets.fromLTRB(18,8,18,24),child:Column(children:[const Text('GENETIC 4114 HUB',style:TextStyle(fontWeight:FontWeight.w900,letterSpacing:1.2)),const SizedBox(height:4),Text(loading?'Memuat profil...':error??'Bertumbuh bersama. Dipersiapkan untuk menjadi berkat.',textAlign:TextAlign.center,style:const TextStyle(color:Colors.white38,fontSize:10))]))),
 ]))),bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:openTab,destinations:const[NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home),label:'Home'),NavigationDestination(icon:Icon(Icons.groups_outlined),selectedIcon:Icon(Icons.groups),label:'Circle'),NavigationDestination(icon:Icon(Icons.route_outlined),selectedIcon:Icon(Icons.route),label:'Journey'),NavigationDestination(icon:Icon(Icons.chat_bubble_outline),selectedIcon:Icon(Icons.chat_bubble),label:'Chat'),NavigationDestination(icon:Icon(Icons.person_outline),selectedIcon:Icon(Icons.person),label:'Saya')]));
 }
}
class _Mood extends StatelessWidget{final String icon,label;final Color color;final bool selected;final VoidCallback tap;const _Mood({required this.icon,required this.label,required this.color,required this.selected,required this.tap});@override Widget build(BuildContext context)=>Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:3),child:InkWell(onTap:tap,borderRadius:BorderRadius.circular(14),child:Container(padding:const EdgeInsets.symmetric(vertical:10,horizontal:2),decoration:BoxDecoration(color:color.withValues(alpha:selected ? .27 : .11),borderRadius:BorderRadius.circular(14),border:Border.all(color:color.withValues(alpha:selected ? .9 : .25))),child:Column(children:[Text(icon,style:const TextStyle(fontSize:20)),const SizedBox(height:4),Text(label,textAlign:TextAlign.center,style:const TextStyle(fontSize:9,fontWeight:FontWeight.w700))])))));}
class _Tile extends StatelessWidget{final IconData icon;final String title,subtitle;final Color color;final VoidCallback tap;const _Tile({required this.icon,required this.title,required this.subtitle,required this.color,required this.tap});@override Widget build(BuildContext context)=>Material(color:geneticSurface,borderRadius:BorderRadius.circular(19),child:InkWell(onTap:tap,borderRadius:BorderRadius.circular(19),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Icon(icon,color:color,size:28),Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:14)),const SizedBox(height:3),Text(subtitle,style:const TextStyle(color:Colors.white60,fontSize:10))])]))));}
