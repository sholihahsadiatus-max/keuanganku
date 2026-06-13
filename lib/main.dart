import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://jgvtqtuaqwwxnprsraud.supabase.co',
    anonKey: 'sb_publishable_aKJgp9XZYLsf_304Kzx-kQ_lGixAz9K',
  );

  runApp(const KeuangankuApp());
}

class KeuangankuApp extends StatelessWidget {
  const KeuangankuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Keuanganku',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF5F7FA),
      ),
      home: LoginScreen(),
    );
  }
}