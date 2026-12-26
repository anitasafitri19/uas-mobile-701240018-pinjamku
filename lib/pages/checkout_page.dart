import 'package:flutter/material.dart';

import '../db.dart';
import '../models.dart';
import '../session.dart';
import '../utils.dart';
import '../whatsapp.dart';
import '../widgets.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const _methods = ['Bayar di Tempat', 'Transfer Bank', 'E-Wallet'];
  final _note = TextEditingController();
  String _method = _methods.first;
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      final userId = Session.user!.id;
      final ids = await Db.i.checkout(userId, _method, _note.text);
      final orders = (await Db.i.orders(userId: userId))
          .where((o) => ids.contains(o.id))
          .toList();
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialog) => AlertDialog(
          title: const Text('Pesanan dibuat'),
          content: const Text(
              'Konfirmasi pembayaran ke admin $adminPhone lewat WhatsApp agar pesanan diproses.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog),
              child: const Text('Nanti'),
            ),
            FilledButton(
              onPressed: () async {
                await confirmToAdmin(context, orders);
                if (dialog.mounted) Navigator.pop(dialog);
              },
              child: const Text('Konfirmasi'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      tabIndex.value = 2;
      Navigator.popUntil(context, (route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;
      showMessage(context, '$e');
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Session.user!;
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: DataView<List<CartLine>>(
        load: () => Db.i.cart(user.id),
        builder: (context, lines) {
          final groups = <String, List<CartLine>>{};
          for (final l in lines) {
            groups.putIfAbsent(l.period, () => []).add(l);
          }
          final subtotal = lines.fold<int>(0, (s, l) => s + l.subtotal);
          final fees = groups.length * serviceFee;

          return ListView(padding: const EdgeInsets.all(16), children: [
            SoftCard(
              child: Column(children: [
                PriceRow('Penyewa', user.nama),
                PriceRow('NIM', user.nim),
                PriceRow('No. HP', user.noHp),
              ]),
            ),
            for (final group in groups.values)
              SoftCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                        '${formatDate(group.first.start)} - ${formatDate(group.first.end)} (${group.first.days} hari)',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    for (final l in group)
                      PriceRow(
                          '${l.item.nama}\n${rupiah(l.item.harga)} x ${l.qty} x ${l.days} hari',
                          rupiah(l.subtotal)),
                  ],
                ),
              ),
            const Text('Metode pembayaran',
                style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              for (final m in _methods)
                ChoiceChip(
                  label: Text(m),
                  selected: _method == m,
                  onSelected: (_) => setState(() => _method = m),
                ),
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              maxLines: 2,
              decoration: const InputDecoration(
                  labelText: 'Catatan (ukuran jas/toga, dll.)'),
            ),
            const SizedBox(height: 12),
            SoftCard(
              child: Column(children: [
                PriceRow('Subtotal sewa', rupiah(subtotal)),
                PriceRow(
                    'Biaya layanan (${groups.length} pesanan)', rupiah(fees)),
                const Divider(),
                PriceRow('Total', rupiah(subtotal + fees), bold: true),
              ]),
            ),
            FilledButton(
              onPressed: _busy || lines.isEmpty ? null : _submit,
              child: const Text('Buat Pesanan'),
            ),
          ]);
        },
      ),
    );
  }
}
