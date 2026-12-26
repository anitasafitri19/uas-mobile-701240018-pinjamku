import 'package:flutter/material.dart';

import '../db.dart';
import '../models.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets.dart';
import 'booking_page.dart';
import 'cart_page.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.itemId});

  final int itemId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Detail Barang'), actions: const [CartButton()]),
      body: DataView<Item?>(
        load: () => Db.i.item(itemId),
        builder: (context, item) {
          if (item == null) {
            return const EmptyState(
                Icons.inventory_2_outlined, 'Barang sudah tidak tersedia.');
          }
          return Column(children: [
            Expanded(
              child: ListView(padding: const EdgeInsets.all(16), children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: SizedBox(
                      height: 260, child: ItemImage(item, iconSize: 110)),
                ),
                const SizedBox(height: 20),
                Text(item.nama,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('${rupiah(item.harga)} / hari',
                    style: const TextStyle(
                        fontSize: 20,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                Wrap(spacing: 8, children: [
                  Chip(label: Text(item.kategori)),
                  Chip(
                    avatar: Icon(
                        item.tersedia > 0 ? Icons.check_circle : Icons.cancel,
                        color: item.tersedia > 0 ? Colors.green : Colors.red),
                    label: Text(item.tersedia > 0
                        ? '${item.tersedia} dari ${item.stok} tersedia'
                        : 'Habis hari ini'),
                  ),
                ]),
                const SizedBox(height: 16),
                const Text('Deskripsi',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(item.deskripsi,
                    style: const TextStyle(
                        color: AppColors.muted, height: 1.5)),
              ]),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    // Tetap bisa dipesan untuk tanggal lain.
                    onPressed: item.stok > 0
                        ? () => openPage(context, BookingPage(item: item))
                        : null,
                    child: const Text('Pilih Tanggal Sewa'),
                  ),
                ),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
