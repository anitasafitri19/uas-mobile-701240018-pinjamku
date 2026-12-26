import 'package:flutter/material.dart';

import '../db.dart';
import '../models.dart';
import '../session.dart';
import '../theme.dart';
import '../widgets.dart';
import 'cart_page.dart';
import 'notification_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _query = '';

  static const _banners = [
    ['Sidang tanpa ribet', 'Sewa jas formal dan proyektor', Icons.school],
    ['Tugas menumpuk?', 'Laptop mulai disewa per hari', Icons.laptop_mac],
    ['Praktikum besok', 'Jas lab dan alat ukur siap pakai', Icons.science],
  ];

  @override
  Widget build(BuildContext context) {
    final name = Session.user?.nama.split(' ').first ?? '';
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Text('Halo, $name'),
        actions: const [NotificationButton(), CartButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: const InputDecoration(
              hintText: 'Cari barang...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 16),
          if (_query.isEmpty) ...[
            SizedBox(
              height: 140,
              child: PageView(
                children: [
                  for (final b in _banners)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppColors.gradient,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Row(children: [
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(b[0] as String,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800)),
                              const SizedBox(height: 6),
                              Text(b[1] as String,
                                  style:
                                      const TextStyle(color: Colors.white70)),
                            ],
                          ),
                        ),
                        Icon(b[2] as IconData, size: 64, color: Colors.white),
                      ]),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const _Title('Kategori'),
            SizedBox(
              height: 112,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                itemBuilder: (context, i) => InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    selectedCategory.value = categories[i];
                    tabIndex.value = 1;
                  },
                  child: SizedBox(
                    width: 92,
                    child: Column(children: [
                      const SizedBox(height: 4),
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.soft,
                        child:
                            Icon(categoryIcons[i], color: AppColors.primary),
                      ),
                      const SizedBox(height: 6),
                      Text(categories[i].replaceFirst('Perlengkapan ', ''),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          style: const TextStyle(fontSize: 12)),
                    ]),
                  ),
                ),
              ),
            ),
          ],
          _Title(_query.isEmpty ? 'Produk' : 'Hasil pencarian'),
          DataView<List<Item>>(
            load: () => Db.i.items(query: _query),
            builder: (context, items) => items.isEmpty
                ? const EmptyState(Icons.search_off, 'Barang tidak ditemukan.')
                : ProductGrid(items, shrink: true),
          ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(text,
            style:
                const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      );
}
