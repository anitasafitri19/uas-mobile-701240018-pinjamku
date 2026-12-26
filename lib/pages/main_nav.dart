import 'package:flutter/material.dart';

import '../db.dart';
import '../session.dart';
import '../widgets.dart';
import 'catalog_page.dart';
import 'home_page.dart';
import 'notification_page.dart';
import 'orders_page.dart';
import 'profile_page.dart';

class MainNav extends StatefulWidget {
  const MainNav({super.key});

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _alertReturns());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Tanggal bisa sudah berganti saat aplikasi dibuka lagi.
    if (state == AppLifecycleState.resumed) notifyDataChanged();
  }

  Future<void> _alertReturns() async {
    final list = await Db.i.reminders(Session.user!.id);
    final urgent = list.where((r) => r.urgent).toList();
    if (!mounted || urgent.isEmpty) return;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        icon: const Icon(Icons.notifications_active_outlined),
        title: Text(urgent.first.title),
        content: Text(urgent.first.message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('Nanti')),
          FilledButton(
              onPressed: () {
                Navigator.pop(dialog);
                openPage(context, const NotificationPage());
              },
              child: const Text('Lihat')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const pages = [
      HomePage(),
      CatalogPage(),
      OrdersPage(history: false),
      OrdersPage(history: true),
      ProfilePage(),
    ];
    return ValueListenableBuilder<int>(
      valueListenable: tabIndex,
      builder: (context, index, _) => Scaffold(
        body: IndexedStack(index: index, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => tabIndex.value = i,
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Beranda'),
            NavigationDestination(
                icon: Icon(Icons.grid_view_outlined),
                selectedIcon: Icon(Icons.grid_view_rounded),
                label: 'Kategori'),
            NavigationDestination(
                icon: Icon(Icons.shopping_bag_outlined),
                selectedIcon: Icon(Icons.shopping_bag),
                label: 'Pesanan'),
            NavigationDestination(
                icon: Icon(Icons.history), label: 'Riwayat'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profil'),
          ],
        ),
      ),
    );
  }
}
