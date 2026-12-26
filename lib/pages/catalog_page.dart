import 'package:flutter/material.dart';

import '../db.dart';
import '../models.dart';
import '../session.dart';
import '../widgets.dart';
import 'cart_page.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  String _query = '';
  bool _availableOnly = false;
  bool _cheapestFirst = false;

  Future<List<Item>> _load(String? category) async {
    var list = await Db.i.items(query: _query, kategori: category);
    if (_availableOnly) list = list.where((i) => i.tersedia > 0).toList();
    if (_cheapestFirst) list.sort((a, b) => a.harga.compareTo(b.harga));
    return list;
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
            label: Text(label),
            selected: selected,
            onSelected: (_) => onTap()),
      );

  Widget _row(List<Widget> children) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(children: children),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Katalog Barang'),
          actions: const [CartButton()]),
      body: ValueListenableBuilder<String?>(
        valueListenable: selectedCategory,
        builder: (context, category, _) => Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                  hintText: 'Cari di katalog...',
                  prefixIcon: Icon(Icons.search)),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          _row([
            _chip('Semua', category == null,
                () => selectedCategory.value = null),
            for (final c in categories)
              _chip(c, category == c, () => selectedCategory.value = c),
          ]),
          _row([
            _chip('Tersedia saja', _availableOnly,
                () => setState(() => _availableOnly = !_availableOnly)),
            _chip('Harga termurah', _cheapestFirst,
                () => setState(() => _cheapestFirst = !_cheapestFirst)),
          ]),
          Expanded(
            child: DataView<List<Item>>(
              load: () => _load(category),
              builder: (context, items) => items.isEmpty
                  ? const EmptyState(
                      Icons.search_off, 'Barang tidak ditemukan.')
                  : ProductGrid(items),
            ),
          ),
        ]),
      ),
    );
  }
}
