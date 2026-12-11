import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _login = TextEditingController();
  final _password = TextEditingController();
  final _api = ApiService();
  late final AnimationController _logoController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  bool busy = false;
  bool obscure = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _logoScale = Tween<double>(begin: .72, end: 1).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutCubic),
    );
    _logoFade = CurvedAnimation(parent: _logoController, curve: Curves.easeIn);
    _logoController.forward();
  }

  @override
  void dispose() {
    _logoController.dispose();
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
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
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
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: Image.asset(
                      'assets/images/genetic_4114.png',
                      height: 230,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.auto_awesome, size: 100,
                        color: Color(0xFFD5B36A),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'WELCOME TO',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 14,
                    fontWeight: FontWeight.w700, letterSpacing: 2.4),
                ),
                const SizedBox(height: 7),
                const Text(
                  '4114 E-MENTORING',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFFD5B36A), fontSize: 23,
                    fontWeight: FontWeight.w900, letterSpacing: 1.0),
                ),
                const SizedBox(height: 5),
                const Text(
                  'GBI JAGAKARSA',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 17,
                    fontWeight: FontWeight.w700, letterSpacing: 1.8),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Bertumbuh. Diperlengkapi. Berdampak.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 34),
                const Text(
                  'Masuk ke akun HUB',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _login,
                  textAlign: TextAlign.center,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: '5 digit terakhir WhatsApp / Email',
                    labelStyle: TextStyle(color: Colors.white70),
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _password,
                  obscureText: obscure,
                  textAlign: TextAlign.center,
                  onSubmitted: (_) => submit(),
                  decoration: InputDecoration(
                    labelText: 'Kata sandi',
                    labelStyle: const TextStyle(color: Colors.white70),
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => obscure = !obscure),
                      icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
                    ),
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 14),
                  Text(error!, textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.redAccent)),
                ],
                const SizedBox(height: 22),
                FilledButton(
                  onPressed: busy ? null : submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFD5B36A),
                    foregroundColor: const Color(0xFF081522),
                    padding: const EdgeInsets.symmetric(vertical: 17),
                  ),
                  child: busy
                    ? const SizedBox(height: 20, width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('MASUK', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
