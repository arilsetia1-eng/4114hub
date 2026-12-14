import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import 'register_screen.dart';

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
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await _api.login(_login.text.trim(), _password.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      if (mounted) {
        setState(() => error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9AA8B8), fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFFB9C5D2), size: 19),
      suffixIcon: suffix,
      filled: true,
      fillColor: const Color(0xFF14283D),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE7C36F), width: 1.2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Scaffold(
      backgroundColor: const Color(0xFF071827),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final coverHeight = (constraints.maxHeight * .67).clamp(250.0, 430.0);
            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(16, 8, 16, 18 + bottomInset),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: coverHeight,
                        child: Image.asset(
                          'assets/images/genetic_login_cover.jpg',
                          fit: BoxFit.contain,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                      const SizedBox(height: 22),
                      TextField(
                        controller: _login,
                        textInputAction: TextInputAction.next,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: _fieldDecoration(
                          hint: '5 digit terakhir WhatsApp / Email',
                          icon: Icons.person_outline,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _password,
                        obscureText: obscure,
                        onSubmitted: (_) => submit(),
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                        decoration: _fieldDecoration(
                          hint: 'Kata sandi',
                          icon: Icons.lock_outline,
                          suffix: IconButton(
                            tooltip: obscure ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                            onPressed: () => setState(() => obscure = !obscure),
                            icon: Icon(
                              obscure ? Icons.visibility : Icons.visibility_off,
                              color: const Color(0xFFB9C5D2),
                              size: 19,
                            ),
                          ),
                        ),
                      ),
                      if (error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFFFF8C8C), fontSize: 13),
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 48,
                        child: FilledButton(
                          onPressed: busy ? null : submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFE7C36F),
                            disabledBackgroundColor: const Color(0xFF9C895B),
                            foregroundColor: const Color(0xFF17202A),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                          ),
                          child: busy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF17202A),
                                  ),
                                )
                              : const Text(
                                  'MASUK',
                                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: TextButton(
                          onPressed: busy ? null : () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const RegisterScreen()),
                          ),
                          child: const Text(
                            'Belum punya akun? DAFTAR MEMBER BARU',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Color(0xFFE7C36F), fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
