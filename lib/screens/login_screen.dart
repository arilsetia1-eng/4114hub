import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _login = TextEditingController();
  final _password = TextEditingController();
  final _api = ApiService();
  bool busy = false;
  bool obscure = true;
  String? error;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (_login.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => error = 'Masukkan ID login dan kata sandi.');
      return;
    }
    setState(() { busy = true; error = null; });
    try {
      await _api.login(_login.text, _password.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
    } catch (e) {
      if (mounted) setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 76,
                  width: 76,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: const Color(0xFFD5B36A), borderRadius: BorderRadius.circular(24)),
                  child: const Text('G', style: TextStyle(color: Color(0xFF081522), fontSize: 42, fontWeight: FontWeight.w900)),
                ),
                const SizedBox(height: 28),
                const Text('GENETIC 4114', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
                const SizedBox(height: 8),
                const Text('Bertumbuh. Diperlengkapi. Berdampak.', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 34),
                const Text('Masuk ke akun HUB', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 18),
                TextField(
                  controller: _login,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: '5 digit terakhir WhatsApp / Email', prefixIcon: Icon(Icons.person_outline)),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _password,
                  obscureText: obscure,
                  onSubmitted: (_) => submit(),
                  decoration: InputDecoration(
                    labelText: 'Kata sandi',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => obscure = !obscure),
                      icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
                    ),
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 14),
                  Text(error!, style: const TextStyle(color: Colors.redAccent)),
                ],
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: busy ? null : submit,
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD5B36A), foregroundColor: const Color(0xFF081522), padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: busy ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('MASUK', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 18),
                const Text('Gunakan kredensial HUB yang sudah Anda miliki. Pendaftaran anggota tetap dilakukan melalui portal HUB.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.5)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
