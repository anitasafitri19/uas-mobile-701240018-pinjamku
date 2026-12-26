import 'package:flutter/material.dart';

import '../db.dart';
import '../models.dart';
import '../utils.dart';
import '../widgets.dart';
import 'item_form_page.dart';

class AdminItemsPage extends StatelessWidget {
  const AdminItemsPage({super.key});

  Future<void> _delete(BuildContext context, Item item) async {
    if (!await confirm(context, 'Hapus ${item.nama}?')) return;
    try {
      await Db.i.deleteItem(item.id!);
    } catch (e) {
      if (context.mounted) showMessage(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Barang')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openPage(context, const ItemFormPage()),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: DataView<List<Item>>(
        load: () => Db.i.items(),
        builder: (context, items) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          children: [
            for (final item in items)
              SoftCard(
                onTap: () => openPage(context, ItemFormPage(item: item)),
                child: Row(children: [
                  SizedBox(
                      width: 56,
                      height: 56,
                      child: ItemImage(item, iconSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.nama,
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                        Text('${rupiah(item.harga)}/hari, stok ${item.stok}'),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Hapus',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _delete(context, item),
                  ),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}
