import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _login = TextEditingController();
  final _password = TextEditingController();
  final _api = ApiService();
  late final AnimationController _intro;
  late final Animation<double> _scale;
  late final Animation<double> _fade;
  bool busy = false;
  bool obscure = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
    _scale = CurvedAnimation(parent: _intro, curve: Curves.easeOutBack);
    _fade = CurvedAnimation(parent: _intro, curve: Curves.easeOut);
    _intro.forward();
  }

  @override
  void dispose() {
    _intro.dispose();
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
      child: LayoutBuilder(builder: (context, constraints) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeTransition(
                  opacity: _fade,
                  child: ScaleTransition(
                    scale: _scale,
                    child: Image.asset('assets/images/genetic_4114_movement.jpg', height: constraints.maxHeight < 720 ? 190 : 245, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 18),
                const Text('WELCOME TO', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 2.2)),
                const SizedBox(height: 10),
                const Text('4114 E-MENTORING', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFD9B96F), fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: .6)),
                const SizedBox(height: 5),
                const Text('GBI JAGAKARSA', textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: 1)),
                const SizedBox(height: 22),
                const Text('Bertumbuh. Diperlengkapi. Berdampak.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 15)),
                const SizedBox(height: 34),
                const Text('Masuk ke akun HUB', textAlign: TextAlign.center, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                const SizedBox(height: 20),
                TextField(controller: _login, textAlign: TextAlign.start, textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: '5 digit terakhir WhatsApp / Email', prefixIcon: Icon(Icons.person_outline))),
                const SizedBox(height: 14),
                TextField(controller: _password, obscureText: obscure, onSubmitted: (_) => submit(),
                  decoration: InputDecoration(labelText: 'Kata sandi', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(
                    onPressed: () => setState(() => obscure = !obscure), icon: Icon(obscure ? Icons.visibility : Icons.visibility_off)))),
                if (error != null) ...[
                  const SizedBox(height: 14),
                  Text(error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent)),
                ],
                const SizedBox(height: 24),
                SizedBox(width: double.infinity, child: FilledButton(
                  onPressed: busy ? null : submit,
                  style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD9B96F), foregroundColor: const Color(0xFF081522),
                    minimumSize: const Size.fromHeight(58), padding: const EdgeInsets.symmetric(vertical: 17), shape: const StadiumBorder()),
                  child: busy ? const SizedBox(height: 21, width: 21, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('MASUK', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                )),
              ],
            ),
          ),
        ),
      )),
    ),
  );
}
