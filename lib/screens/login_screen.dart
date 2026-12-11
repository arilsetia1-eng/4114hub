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
  bool _showBrand = false;
  @override
  void initState() { super.initState(); Future.delayed(const Duration(milliseconds: 80), () { if (mounted) setState(() => _showBrand = true); }); }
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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AnimatedOpacity(
                  opacity: _showBrand ? 1 : 0,
                  duration: const Duration(milliseconds: 1400),
                  curve: Curves.easeOut,
                  child: AnimatedScale(
                    scale: _showBrand ? 1 : 0.82,
                    duration: const Duration(milliseconds: 1400),
                    curve: Curves.easeOutCubic,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/genetic_4114_movement.png',
                          width: 250,
                          height: 284,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => const Icon(
                            Icons.image_not_supported_outlined,
                            size: 72,
                            color: Color(0xFFD5B36A),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'WELCOME TO',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 17, letterSpacing: 2, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '4114 E-MENTORING',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 23, color: Color(0xFFD5B36A), fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'GBI JAGAKARSA',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Text('Bertumbuh. Diperlengkapi. Berdampak.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 34),
                const Text('Masuk ke akun HUB', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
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
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
