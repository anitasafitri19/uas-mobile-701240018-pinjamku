import 'package:flutter/material.dart';

import '../db.dart';
import '../models.dart';
import '../session.dart';
import '../utils.dart';
import '../widgets.dart';
import 'checkout_page.dart';

class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return DataView<List<CartLine>>(
      load: () async {
        final user = Session.user;
        return user == null ? <CartLine>[] : await Db.i.cart(user.id);
      },
      builder: (context, lines) => IconButton(
        tooltip: 'Keranjang',
        onPressed: () => openPage(context, const CartPage()),
        icon: Badge(
          isLabelVisible: lines.isNotEmpty,
          label: Text('${lines.length}'),
          child: const Icon(Icons.shopping_cart_outlined),
        ),
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang Penyewaan')),
      body: DataView<List<CartLine>>(
        load: () => Db.i.cart(Session.user!.id),
        builder: (context, lines) {
          if (lines.isEmpty) {
            return const EmptyState(
                Icons.shopping_cart_outlined, 'Keranjang masih kosong.');
          }
          final subtotal = lines.fold<int>(0, (s, l) => s + l.subtotal);
          return Column(children: [
            Expanded(
              child: ListView(padding: const EdgeInsets.all(16), children: [
                for (final l in lines)
                  SoftCard(
                    child: Row(children: [
                      SizedBox(
                          width: 64,
                          height: 64,
                          child: ItemImage(l.item, iconSize: 30)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${l.item.nama} x${l.qty}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                            Text(
                                '${formatDate(l.start)} - ${formatDate(l.end)} (${l.days} hari)',
                                style: const TextStyle(fontSize: 12)),
                            Text(rupiah(l.subtotal)),
                            if (l.expired)
                              const Text('Tanggal sudah lewat',
                                  style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Hapus',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => Db.i.removeCartLine(l.id),
                      ),
                    ]),
                  ),
              ]),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  PriceRow('Subtotal', rupiah(subtotal), bold: true),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: lines.any((l) => l.expired)
                          ? null
                          : () => openPage(context, const CheckoutPage()),
                      child: const Text('Checkout'),
                    ),
                  ),
                ]),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
