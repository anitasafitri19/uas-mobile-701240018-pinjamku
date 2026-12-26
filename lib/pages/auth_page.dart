import 'package:flutter/material.dart';

import '../db.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets.dart';
import 'main_nav.dart';

/// Satu halaman untuk Login dan Registrasi.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _nim = TextEditingController();
  final _noHp = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _hidden = true;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_nama, _nim, _noHp, _email, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final user = _register
          ? await Db.i.register(
              nama: _nama.text,
              nim: _nim.text,
              email: _email.text,
              noHp: _noHp.text,
              password: _password.text)
          : await Db.i.login(_email.text, _password.text);
      await Session.signIn(user);
      if (!mounted) return;
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const MainNav()));
    } catch (e) {
      if (!mounted) return;
      showMessage(context, '$e');
      setState(() => _busy = false);
    }
  }

  Widget _field(TextEditingController c, String label, IconData icon,
      {TextInputType? type, String? Function(String)? check}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: type,
        decoration:
            InputDecoration(labelText: label, prefixIcon: Icon(icon)),
        validator: (v) {
          final value = (v ?? '').trim();
          if (value.isEmpty) return '$label wajib diisi';
          return check?.call(value);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.backpack_outlined,
                      size: 64, color: AppColors.primary),
                  const SizedBox(height: 16),
                  Text(_register ? 'Buat Akun' : 'Selamat Datang',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 24),
                  if (_register) ...[
                    _field(_nama, 'Nama lengkap', Icons.person_outline),
                    _field(_nim, 'NIM', Icons.badge_outlined),
                    _field(_noHp, 'No. HP', Icons.phone_outlined,
                        type: TextInputType.phone),
                  ],
                  _field(_email, 'Email', Icons.mail_outline,
                      type: TextInputType.emailAddress,
                      check: (v) => v.contains('@') && v.contains('.')
                          ? null
                          : 'Format email tidak valid'),
                  TextFormField(
                    controller: _password,
                    obscureText: _hidden,
                    decoration: InputDecoration(
                      labelText: 'Kata sandi',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_hidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => _hidden = !_hidden),
                      ),
                    ),
                    validator: (v) =>
                        (v ?? '').length < 6 ? 'Minimal 6 karakter' : null,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: Text(_register ? 'Daftar' : 'Masuk'),
                  ),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () => setState(() => _register = !_register),
                    child: Text(_register
                        ? 'Sudah punya akun? Masuk'
                        : 'Belum punya akun? Daftar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
