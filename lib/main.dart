import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/api_service.dart';
import 'app_theme.dart';

void main() => runApp(const GeneticApp());

class GeneticApp extends StatelessWidget {
  const GeneticApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'GENETIC 4114 Mobile',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: geneticInk,
      colorScheme: ColorScheme.fromSeed(seedColor: geneticPurple, brightness: Brightness.dark, surface: geneticSurface, primary: geneticPurple, secondary: geneticPink),
      appBarTheme: const AppBarTheme(backgroundColor: geneticInk, foregroundColor: Colors.white, elevation: 0),
      cardTheme: CardThemeData(color: geneticSurface, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: const Color(0xFF1A1230), indicatorColor: geneticPurple.withValues(alpha: .25), labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: geneticSurface, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
    ),
    home: const EntryGate(),
  );
}

class EntryGate extends StatefulWidget { const EntryGate({super.key}); @override State<EntryGate> createState() => _EntryGateState(); }
class _EntryGateState extends State<EntryGate> {
  final api = ApiService(); bool checking = true; bool signedIn = false;
  @override void initState() { super.initState(); _check(); }
  Future<void> _check() async { var ok = await api.hasToken(); if (ok) { try { await api.me(); } catch (_) { await api.logout(); ok = false; } } if (mounted) setState(() { signedIn = ok; checking = false; }); }
  @override Widget build(BuildContext context) { if (checking) return const Scaffold(body: Center(child: CircularProgressIndicator())); return signedIn ? const HomeScreen() : const LoginScreen(); }
}
