import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'community_screen.dart';
import 'learning_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';
import 'avatar_modules_screen.dart';

const _ink = Color(0xFF17104A);
const _purple = Color(0xFF6827E8);
const _lavender = Color(0xFFF4F0FF);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> {
  final api = ApiService();
  Map<String,dynamic>? user;
  bool loading = true;
  String? error;
  int tab = 0;
  @override void initState(){ super.initState(); refresh(); }
  Future<void> refresh() async {
    setState((){loading=true; error=null;});
    try { final u=await api.me(); if(mounted) setState(()=>user=u); }
    catch(e){ if(mounted) setState(()=>error=e.toString().replaceFirst('Exception: ','')); }
    finally { if(mounted) setState(()=>loading=false); }
  }
  Future<void> signOut() async {
    await api.logout(); if(!mounted)return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder:(_)=>const LoginScreen()),(_)=>false);
  }
  void open(String name)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AvatarModuleScreen(module:name)));
  void openTab(int i){
    setState(()=>tab=i);
    if(i==1) Navigator.push(context,MaterialPageRoute(builder:(_)=>const CommunityScreen()));
    if(i==2) Navigator.push(context,MaterialPageRoute(builder:(_)=>const LearningScreen()));
    if(i==3) open('My People');
    if(i==4) Navigator.push(context,MaterialPageRoute(builder:(_)=>const ProfileScreen()));
  }
  @override Widget build(BuildContext context){
    final name=(user?['name']??'Nova').toString().trim();
    final first=name.isEmpty?'Nova':name.split(' ').first;
    return Scaffold(
      backgroundColor:_lavender,
      body:SafeArea(child:RefreshIndicator(
        onRefresh:refresh,color:_purple,
        child:CustomScrollView(slivers:[
          SliverToBoxAdapter(child:Padding(
            padding:const EdgeInsets.fromLTRB(18,12,18,8),
            child:Row(children:[
              Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                Text('Halo, $first! 👋',style:const TextStyle(color:_ink,fontSize:21,fontWeight:FontWeight.w900)),
                const SizedBox(height:3),
                const Text('Selamat datang di GENETIC 4114',style:TextStyle(color:_ink,fontSize:11)),
              ])),
              IconButton(onPressed:()=>open('Tim Care'),icon:const Icon(Icons.notifications_none_rounded,color:_ink)),
              IconButton(onPressed:signOut,icon:const Icon(Icons.logout_rounded,color:_ink)),
            ]),
          )),
          SliverToBoxAdapter(child:Padding(
            padding:const EdgeInsets.fromLTRB(16,4,16,14),
            child:Container(
              height:105,padding:const EdgeInsets.all(12),
              decoration:BoxDecoration(
                borderRadius:BorderRadius.circular(22),
                gradient:const LinearGradient(colors:[Color(0xFF21105E),Color(0xFF7C35DB),Color(0xFF342078)]),
                boxShadow:[BoxShadow(color:_purple.withValues(alpha:.22),blurRadius:14,offset:const Offset(0,6))],
              ),
              child:Row(children:[
                Container(width:76,height:82,decoration:BoxDecoration(color:Colors.white.withValues(alpha:.12),borderRadius:BorderRadius.circular(18)),
                  child:const Icon(Icons.face_3_rounded,size:62,color:Color(0xFFFFD6F1))),
                const SizedBox(width:12),
                const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[
                  Row(children:[Icon(Icons.stars_rounded,color:Color(0xFFFFD65A),size:20),SizedBox(width:5),Text('Level 3',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:15))]),
                  Text('Growth Builder',style:TextStyle(color:Colors.white70,fontSize:10)),
                  SizedBox(height:10),
                  ClipRRect(borderRadius:BorderRadius.all(Radius.circular(8)),child:LinearProgressIndicator(value:.62,minHeight:7,backgroundColor:Colors.white24,valueColor:AlwaysStoppedAnimation(Color(0xFFFFD65A)))),
                  SizedBox(height:5),
                  Text('620 / 1.000 XP',style:TextStyle(color:Colors.white,fontSize:10)),
                ])),
              ]),
            ),
          )),
          SliverPadding(padding:const EdgeInsets.fromLTRB(14,0,14,18),sliver:SliverGrid(
            gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,mainAxisSpacing:9,crossAxisSpacing:9,childAspectRatio:1.12),
            delegate:SliverChildListDelegate([
              _MenuTile(icon:Icons.groups_rounded,label:'My Circle',color:Color(0xFF7125D8),tap:()=>open('My Circle')),
              _MenuTile(icon:Icons.school_rounded,label:'My Space',color:Color(0xFFE33B9B),tap:()=>open('My Space')),
              _MenuTile(icon:Icons.favorite_rounded,label:'GENI & TICO',color:Color(0xFF9C35E8),tap:()=>open('My Mentor')),
              _MenuTile(icon:Icons.people_alt_rounded,label:'My Mentor',color:Color(0xFFE43D8A),tap:()=>open('My Mentor')),
              _MenuTile(icon:Icons.psychology_alt_rounded,label:'Psikologi',color:Color(0xFF8545E8),tap:()=>open('Psikologi')),
              _MenuTile(icon:Icons.monitor_heart_rounded,label:'Daily Pulse',color:Color(0xFFE54B9A),tap:()=>open('Daily Pulse')),
              _MenuTile(icon:Icons.health_and_safety_rounded,label:'Tim Care',color:Color(0xFF3158E8),tap:()=>open('Tim Care')),
              _MenuTile(icon:Icons.school_outlined,label:'4114 Academy',color:Color(0xFFF0A51D),tap:()=>open('4114 Academy')),
              _MenuTile(icon:Icons.route_rounded,label:'My Journey',color:Color(0xFF26B987),tap:()=>open('My Journey')),
              _MenuTile(icon:Icons.people_rounded,label:'My People',color:Color(0xFF7125D8),tap:()=>open('My People')),
              _MenuTile(icon:Icons.bolt_rounded,label:'My Impact',color:Color(0xFF9C35E8),tap:()=>open('My Impact')),
              _MenuTile(icon:Icons.more_horiz_rounded,label:'Lainnya',color:Color(0xFF74708B),tap:()=>open('Kanal Anonim')),
            ]),
          )),
          SliverToBoxAdapter(child:Padding(
            padding:const EdgeInsets.fromLTRB(18,0,18,22),
            child:Text(loading?'Memuat profil...':error??'Bertumbuh · Diperlengkapi · Berdampak',textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFF77718F),fontSize:10)),
          )),
        ]),
      )),
      bottomNavigationBar:NavigationBar(
        height:66,backgroundColor:Colors.white,indicatorColor:const Color(0xFFEDE3FF),
        selectedIndex:tab,onDestinationSelected:openTab,
        labelBehavior:NavigationDestinationLabelBehavior.alwaysShow,
        destinations:const[
          NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home_rounded),label:'Beranda'),
          NavigationDestination(icon:Icon(Icons.groups_outlined),selectedIcon:Icon(Icons.groups_rounded),label:'Circle'),
          NavigationDestination(icon:Icon(Icons.school_outlined),selectedIcon:Icon(Icons.school_rounded),label:'Academy'),
          NavigationDestination(icon:Icon(Icons.chat_bubble_outline),selectedIcon:Icon(Icons.chat_bubble),label:'Chat'),
          NavigationDestination(icon:Icon(Icons.person_outline),selectedIcon:Icon(Icons.person),label:'Saya'),
        ],
      ),
    );
  }
}
class _MenuTile extends StatelessWidget{
  final IconData icon; final String label; final Color color; final VoidCallback tap;
  const _MenuTile({required this.icon,required this.label,required this.color,required this.tap});
  @override Widget build(BuildContext context)=>Material(
    color:Colors.white,borderRadius:BorderRadius.circular(17),
    elevation:2,shadowColor:const Color(0x221C1450),
    child:InkWell(onTap:tap,borderRadius:BorderRadius.circular(17),child:Padding(
      padding:const EdgeInsets.symmetric(horizontal:4,vertical:10),
      child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
        Icon(icon,color:color,size:27),const SizedBox(height:6),
        Text(label,textAlign:TextAlign.center,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Color(0xFF201744),fontWeight:FontWeight.w800,fontSize:10)),
      ]),
    )),
  );
}
