import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _api = ApiService();
  bool _busy = false;
  bool _obscure = true;
  String? _error;
  String? _success;

  @override
  void dispose() {
    _name.dispose(); _email.dispose(); _phone.dispose();
    _password.dispose(); _confirm.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: const Color(0xFFB9C5D2)),
    labelStyle: const TextStyle(color: Color(0xFFB9C5D2)),
    filled: true, fillColor: const Color(0xFF14283D),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE7C36F))),
  );

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty || _email.text.trim().isEmpty || _phone.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() { _error = 'Semua data wajib diisi.'; _success = null; }); return;
    }
    if (_password.text.length < 10) {
      setState(() { _error = 'Password minimal 10 karakter.'; _success = null; }); return;
    }
    if (_password.text != _confirm.text) {
      setState(() { _error = 'Konfirmasi password tidak sama.'; _success = null; }); return;
    }
    setState(() { _busy = true; _error = null; _success = null; });
    try {
      await _api.register(fullName: _name.text, email: _email.text, phone: _phone.text, password: _password.text);
      if (!mounted) return;
      setState(() { _success = 'Pendaftaran diterima. Status keanggotaan menunggu verifikasi pengurus. Silakan kembali ke halaman login.'; });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF071827),
    appBar: AppBar(backgroundColor: const Color(0xFF071827), foregroundColor: Colors.white, title: const Text('Daftar Member Baru')),
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: ListView(padding: const EdgeInsets.all(20), children: [
        const SizedBox(height: 8),
        const Text('Bergabung dengan GENETIC 4114', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Gunakan data yang benar. Sistem akan memeriksa apakah nama, email, atau WhatsApp sudah terdaftar.', style: TextStyle(color: Color(0xFFB9C5D2), height: 1.5)),
        const SizedBox(height: 22),
        TextField(controller: _name, textCapitalization: TextCapitalization.words, decoration: _decoration('Nama lengkap', Icons.person_outline), style: const TextStyle(color: Colors.white)),
        const SizedBox(height: 12),
        TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: _decoration('Email aktif', Icons.email_outlined), style: const TextStyle(color: Colors.white)),
        const SizedBox(height: 12),
        TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: _decoration('Nomor WhatsApp', Icons.phone_android), style: const TextStyle(color: Colors.white)),
        const SizedBox(height: 12),
        TextField(controller: _password, obscureText: _obscure, decoration: _decoration('Password (minimal 10 karakter)', Icons.lock_outline).copyWith(suffixIcon: IconButton(onPressed: () => setState(() => _obscure = !_obscure), icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off, color: const Color(0xFFB9C5D2)))), style: const TextStyle(color: Colors.white)),
        const SizedBox(height: 12),
        TextField(controller: _confirm, obscureText: _obscure, decoration: _decoration('Konfirmasi password', Icons.lock_reset), style: const TextStyle(color: Colors.white)),
        if (_error != null) ...[const SizedBox(height: 14), Text(_error!, style: const TextStyle(color: Color(0xFFFF8C8C)), textAlign: TextAlign.center)],
        if (_success != null) ...[const SizedBox(height: 14), Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFF123B35), borderRadius: BorderRadius.circular(12)), child: Text(_success!, style: const TextStyle(color: Color(0xFF9CE4C5), height: 1.4)))],
        const SizedBox(height: 18),
        SizedBox(height: 50, child: FilledButton(onPressed: _busy || _success != null ? null : _submit, style: FilledButton.styleFrom(backgroundColor: const Color(0xFFE7C36F), foregroundColor: const Color(0xFF17202A)), child: _busy ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('DAFTAR SEKARANG', style: TextStyle(fontWeight: FontWeight.w900)))),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Kembali ke Login', style: TextStyle(color: Color(0xFFE7C36F)))),
        const SizedBox(height: 10),
        const Text('Pendaftaran hanya untuk orang yang belum tercatat sebagai anggota. Jika nama sudah terdaftar, hubungi administrator untuk verifikasi akun.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF9AA8B8), fontSize: 12, height: 1.4)),
      ]),
    ))),
  );
}
