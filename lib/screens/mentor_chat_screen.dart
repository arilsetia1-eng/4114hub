import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../services/api_service.dart';

class MentorChatScreen extends StatefulWidget {
  final String mentorType;
  const MentorChatScreen({super.key, required this.mentorType});
  @override State<MentorChatScreen> createState() => _MentorChatScreenState();
}

class _MentorChatScreenState extends State<MentorChatScreen> {
  final _api = ApiService();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  int? _threadId;
  List<dynamic> _items = [];
  bool _loading = true, _sending = false;
  String? _error;
  bool get _geni => widget.mentorType == 'geni';
  String get _name => _geni ? 'GENI' : 'TICO';
  Color get _accent => _geni ? const Color(0xFFE56AB7) : const Color(0xFF64C8D8);

  @override void initState() { super.initState(); _load(); }
  @override void dispose() { _input.dispose(); _scroll.dispose(); super.dispose(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final thread = await _api.mentorThread(widget.mentorType);
      final id = int.tryParse('${thread['id']}');
      if (id == null) throw Exception('ID percakapan tidak valid.');
      final items = await _api.mentorMessages(id);
      if (!mounted) return;
      setState(() { _threadId = id; _items = items; _loading = false; });
      _toBottom();
    } catch (e) { if (!mounted) return; setState(() { _loading = false; _error = '$e'.replaceFirst('Exception: ', ''); }); }
  }

  Future<void> _send() async {
    final text = _input.text.trim(); final id = _threadId;
    if (text.isEmpty || id == null || _sending) return;
    _input.clear(); setState(() { _sending = true; _error = null; });
    try {
      final result = await _api.sendMentorMessage(id, text);
      final items = await _api.mentorMessages(id);
      if (!mounted) return;
      setState(() { _items = items; _sending = false; _error = result['ai_ready'] == true ? null : (result['message']?.toString() ?? 'Pesan tersimpan. Balasan AI belum tersedia.'); }); _toBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() { _sending = false; _error = '$e'.replaceFirst('Exception: ', ''); });
    }
  }
  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) { if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 220), curve: Curves.easeOut); });

  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(titleSpacing: 0, title: Row(children: [
      CircleAvatar(backgroundColor: _accent.withValues(alpha:.22), child: Text(_geni ? 'G' : 'T', style: TextStyle(color:_accent,fontWeight:FontWeight.w900))),
      const SizedBox(width:10), Column(crossAxisAlignment:CrossAxisAlignment.start, children:[Text(_name,style:const TextStyle(fontWeight:FontWeight.w900)),const Text('Virtual Mentor · GENETIC 4114',style:TextStyle(fontSize:10,color:Colors.white60))])
    ]), actions:[IconButton(onPressed:_load,icon:const Icon(Icons.refresh))]),
    body: Column(children:[
      Container(width:double.infinity,margin:const EdgeInsets.fromLTRB(14,10,14,6),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:geneticSurface,borderRadius:BorderRadius.circular(15)),child:Text(_geni ? 'Aku GENI, AI virtual yang hangat dan siap mendengarkan. Aku dapat membantu refleksi awal dan menghubungkanmu dengan pendamping manusia bila diperlukan.' : 'Aku TICO, AI virtual yang suportif dan terstruktur. Kita bisa menyusun tujuan dan langkah nyata. Aku bukan pengganti mentor atau profesional.' ,style:const TextStyle(fontSize:11,height:1.4,color:Colors.white70))),
      if (_error != null) Container(margin:const EdgeInsets.all(10),padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:Colors.orange.withValues(alpha:.12),borderRadius:BorderRadius.circular(10)),child:Text(_error!,style:const TextStyle(fontSize:11))),
      Expanded(child:_loading ? const Center(child:CircularProgressIndicator()) : _items.isEmpty ? Center(child:Column(mainAxisSize:MainAxisSize.min,children:[CircleAvatar(radius:34,backgroundColor:_accent.withValues(alpha:.2),child:Text(_geni?'G':'T',style:TextStyle(color:_accent,fontSize:28,fontWeight:FontWeight.w900))),const SizedBox(height:12),Text('Mulai percakapan dengan $_name',style:const TextStyle(fontWeight:FontWeight.w800)),const SizedBox(height:5),const Text('Pesan dan riwayat percakapan tersimpan di akunmu.',style:TextStyle(color:Colors.white60,fontSize:11))])) : ListView.builder(controller:_scroll,padding:const EdgeInsets.all(14),itemCount:_items.length,itemBuilder:(c,i){final m=Map<String,dynamic>.from(_items[i] as Map);final mine='${m['sender_type']}'=='member';return Align(alignment:mine?Alignment.centerRight:Alignment.centerLeft,child:Container(constraints:const BoxConstraints(maxWidth:310),margin:const EdgeInsets.only(bottom:9),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:mine?geneticPurple:const Color(0xFF34294B),borderRadius:BorderRadius.circular(16)),child:Text('${m['body']??''}',style:const TextStyle(height:1.4,fontSize:13))));})),
      SafeArea(top:false,child:Container(padding:const EdgeInsets.fromLTRB(12,8,12,8),decoration:const BoxDecoration(color:Color(0xFF1C1530),border:Border(top:BorderSide(color:Colors.white12))),child:Row(children:[Expanded(child:TextField(controller:_input,minLines:1,maxLines:4,textInputAction:TextInputAction.send,onSubmitted:(_)=>_send(),decoration:InputDecoration(hintText:'Ketik pesan untuk $_name...',filled:true,fillColor:geneticSurface,contentPadding:const EdgeInsets.symmetric(horizontal:14,vertical:11),border:OutlineInputBorder(borderRadius:BorderRadius.circular(24),borderSide:BorderSide.none)))),const SizedBox(width:7),IconButton.filled(onPressed:_sending||_threadId==null?null:_send,style:IconButton.styleFrom(backgroundColor:geneticPurple),icon:_sending?const SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2)):const Icon(Icons.send_rounded))]))),
    ]));
}
