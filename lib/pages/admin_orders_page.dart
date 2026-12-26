import 'package:flutter/material.dart';

import '../db.dart';
import '../models.dart';
import '../widgets.dart';
import 'orders_page.dart';

class AdminOrdersPage extends StatelessWidget {
  const AdminOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Pesanan')),
      body: DataView<List<Order>>(
        load: () => Db.i.orders(),
        builder: (context, orders) => orders.isEmpty
            ? const EmptyState(
                Icons.receipt_long_outlined, 'Belum ada pesanan.')
            : ListView(padding: const EdgeInsets.all(16), children: [
                for (final o in orders) OrderCard(o, admin: true),
              ]),
      ),
    );
  }
}
