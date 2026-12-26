import 'package:flutter/material.dart';

import '../db.dart';
import '../models.dart';
import '../session.dart';
import '../utils.dart';
import '../widgets.dart';
import 'order_detail_page.dart';

/// Tab Pesanan (aktif) dan tab Riwayat (selesai/dibatalkan).
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key, required this.history});

  final bool history;

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  String? _status;

  @override
  Widget build(BuildContext context) {
    final all = widget.history ? OrderStatus.done : OrderStatus.active;
    return Scaffold(
      appBar: AppBar(
          title: Text(
              widget.history ? 'Riwayat Penyewaan' : 'Pesanan Saya')),
      body: Column(children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            for (final s in <String?>[null, ...all])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(s ?? 'Semua'),
                  selected: _status == s,
                  onSelected: (_) => setState(() => _status = s),
                ),
              ),
          ]),
        ),
        Expanded(
          child: DataView<List<Order>>(
            load: () => Db.i.orders(
              userId: Session.user!.id,
              statuses: _status == null ? all : [_status!],
            ),
            builder: (context, orders) {
              if (orders.isEmpty) {
                return EmptyState(
                  widget.history ? Icons.history : Icons.shopping_bag_outlined,
                  widget.history
                      ? 'Belum ada riwayat transaksi.'
                      : 'Belum ada pesanan aktif.',
                );
              }
              final spent = orders
                  .where((o) => o.status == OrderStatus.selesai)
                  .fold<int>(0, (s, o) => s + o.total);
              return ListView(padding: const EdgeInsets.all(16), children: [
                if (widget.history)
                  SoftCard(
                    child: PriceRow('Total transaksi selesai', rupiah(spent),
                        bold: true),
                  ),
                for (final o in orders) OrderCard(o),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

class OrderCard extends StatelessWidget {
  const OrderCard(this.order, {super.key, this.admin = false});

  final Order order;
  final bool admin;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: () => openPage(
          context, OrderDetailPage(orderId: order.id, admin: admin)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text(order.code,
                  style: const TextStyle(fontWeight: FontWeight.w800))),
          StatusChip(order.status),
        ]),
        const SizedBox(height: 8),
        if (admin) Text('${order.penyewa} (${order.nim})'),
        Text(order.summary, maxLines: 2, overflow: TextOverflow.ellipsis),
        Text('${formatDate(order.start)} - ${formatDate(order.end)}',
            style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 6),
        Text(rupiah(order.total),
            style: const TextStyle(fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
