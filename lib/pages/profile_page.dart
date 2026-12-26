import 'package:flutter/material.dart';

import '../db.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets.dart';
import 'admin_items_page.dart';
import 'admin_orders_page.dart';
import 'auth_page.dart';
import 'cart_page.dart';
import 'notification_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Future<void> _edit() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => const _EditProfileDialog(),
    );
    if (saved == true && mounted) setState(() {});
  }

  Future<void> _logout() async {
    if (!await confirm(context, 'Keluar dari akun?')) return;
    await Session.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const AuthPage()), (_) => false);
  }

  Widget _menu(IconData icon, String label, VoidCallback onTap) => SoftCard(
        onTap: onTap,
        child: Row(children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 14),
          Expanded(child: Text(label)),
          const Icon(Icons.chevron_right),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final user = Session.user;
    if (user == null) return const SizedBox.shrink();
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(24)),
          child: Column(children: [
            CircleAvatar(
              radius: 38,
              backgroundColor: Colors.white,
              child: Text(user.nama.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                      fontSize: 30,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 12),
            Text(user.nama,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800)),
            Text(user.isAdmin ? 'Administrator' : 'NIM ${user.nim}',
                style: const TextStyle(color: Colors.white70)),
            Text(user.email, style: const TextStyle(color: Colors.white70)),
            Text(user.noHp, style: const TextStyle(color: Colors.white70)),
          ]),
        ),
        const SizedBox(height: 16),
        _menu(Icons.edit_outlined, 'Edit profil', _edit),
        _menu(Icons.shopping_cart_outlined, 'Keranjang',
            () => openPage(context, const CartPage())),
        _menu(Icons.notifications_outlined, 'Notifikasi',
            () => openPage(context, const NotificationPage())),
        if (user.isAdmin) ...[
          _menu(Icons.inventory_2_outlined, 'Kelola barang',
              () => openPage(context, const AdminItemsPage())),
          _menu(Icons.fact_check_outlined, 'Kelola pesanan',
              () => openPage(context, const AdminOrdersPage())),
        ],
        _menu(Icons.logout, 'Keluar', _logout),
      ]),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog();

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _nama = TextEditingController(text: Session.user!.nama);
  final _nim = TextEditingController(text: Session.user!.nim);
  final _noHp = TextEditingController(text: Session.user!.noHp);

  @override
  void dispose() {
    _nama.dispose();
    _nim.dispose();
    _noHp.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final values = [_nama, _nim, _noHp].map((c) => c.text.trim()).toList();
    if (values.any((v) => v.isEmpty)) {
      showMessage(context, 'Semua kolom wajib diisi.');
      return;
    }
    final id = Session.user!.id;
    await Db.i.updateUser(id, values[0], values[1], values[2]);
    Session.user = await Db.i.userById(id);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profil'),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: _nama,
              decoration: const InputDecoration(labelText: 'Nama')),
          const SizedBox(height: 10),
          TextField(
              controller: _nim,
              decoration: const InputDecoration(labelText: 'NIM')),
          const SizedBox(height: 10),
          TextField(
              controller: _noHp,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'No. HP')),
        ]),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal')),
        FilledButton(onPressed: _save, child: const Text('Simpan')),
      ],
    );
  }
}
