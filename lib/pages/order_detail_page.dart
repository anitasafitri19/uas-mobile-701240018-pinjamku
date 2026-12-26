import 'package:flutter/material.dart';

import '../db.dart';
import '../models.dart';
import '../session.dart';
import '../utils.dart';
import '../whatsapp.dart';
import '../widgets.dart';

class OrderDetailPage extends StatelessWidget {
  const OrderDetailPage({super.key, required this.orderId, this.admin = false});

  final int orderId;
  final bool admin;

  Future<Order?> _load() async {
    final list =
        await Db.i.orders(userId: admin ? null : Session.user!.id);
    for (final o in list) {
      if (o.id == orderId) return o;
    }
    return null;
  }

  Future<void> _change(BuildContext context, String status) async {
    if (!await confirm(context, 'Ubah status menjadi "$status"?')) return;
    try {
      await Db.i.updateStatus(orderId, status);
    } catch (e) {
      if (context.mounted) showMessage(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan')),
      body: DataView<Order?>(
        load: _load,
        builder: (context, o) {
          if (o == null) {
            return const EmptyState(
                Icons.receipt_long_outlined, 'Pesanan tidak ditemukan.');
          }
          // Penyewa hanya boleh membatalkan pesanan yang belum disetujui.
          final actions = admin
              ? OrderStatus.next[o.status]!
              : o.status == OrderStatus.menunggu
                  ? [OrderStatus.dibatalkan]
                  : <String>[];
          return ListView(padding: const EdgeInsets.all(16), children: [
            SoftCard(
              child: Column(children: [
                Row(children: [
                  Expanded(
                      child: Text(o.code,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800))),
                  StatusChip(o.status),
                ]),
                const SizedBox(height: 12),
                PriceRow('Dipesan', formatDate(o.createdAt)),
                PriceRow('Penyewa', o.penyewa),
                PriceRow('NIM', o.nim),
                PriceRow('Mulai', formatDate(o.start)),
                PriceRow('Selesai', formatDate(o.end)),
                PriceRow('Durasi', '${o.days} hari'),
                PriceRow('Pembayaran', o.metode),
              ]),
            ),
            SoftCard(
              child: Column(children: [
                for (final i in o.items)
                  PriceRow(
                      '${i.nama} (${i.qty} x ${o.days} hari)',
                      rupiah(i.harga * i.qty * o.days)),
                PriceRow('Biaya layanan', rupiah(o.biayaLayanan)),
                const Divider(),
                PriceRow('Total', rupiah(o.total), bold: true),
              ]),
            ),
            if (o.catatan.isNotEmpty)
              SoftCard(child: Text('Catatan: ${o.catatan}')),
            if (!admin && o.status == OrderStatus.menunggu)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FilledButton.icon(
                  onPressed: () => confirmToAdmin(context, [o]),
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('Konfirmasi ke Admin ($adminPhone)'),
                ),
              ),
            for (final s in actions)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: s == OrderStatus.dibatalkan
                    ? OutlinedButton(
                        onPressed: () => _change(context, s),
                        child: const Text('Batalkan Pesanan'))
                    : FilledButton(
                        onPressed: () => _change(context, s),
                        child: Text('Tandai "$s"')),
              ),
          ]);
        },
      ),
    );
  }
}
