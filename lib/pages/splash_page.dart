import 'package:flutter/material.dart';

import '../db.dart';
import '../session.dart';
import '../theme.dart';
import 'auth_page.dart';
import 'main_nav.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final delay = Future<void>.delayed(const Duration(seconds: 2));
      await Db.i.db;
      await Session.restore();
      await delay;
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              Session.user == null ? const AuthPage() : const MainNav(),
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.gradient),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 52,
              backgroundColor: Colors.white,
              child: Icon(Icons.backpack_outlined,
                  size: 54, color: AppColors.primary),
            ),
            const SizedBox(height: 24),
            const Text('PINJAMKU',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    letterSpacing: 4,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            const Text('Sewa perlengkapan kuliah, lebih mudah',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 40),
            if (_error == null)
              const CircularProgressIndicator(color: Colors.white)
            else
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Gagal memulai: $_error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white)),
              ),
          ],
        ),
      ),
    );
  }
}
