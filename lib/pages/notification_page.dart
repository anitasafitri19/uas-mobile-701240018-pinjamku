import 'package:flutter/material.dart';

import '../db.dart';
import '../models.dart';
import '../session.dart';
import '../widgets.dart';
import 'order_detail_page.dart';

class NotificationButton extends StatelessWidget {
  const NotificationButton({super.key});

  @override
  Widget build(BuildContext context) {
    return DataView<List<Reminder>>(
      load: () async {
        final user = Session.user;
        return user == null ? <Reminder>[] : await Db.i.reminders(user.id);
      },
      builder: (context, list) => IconButton(
        tooltip: 'Notifikasi',
        onPressed: () => openPage(context, const NotificationPage()),
        icon: Badge(
          isLabelVisible: list.isNotEmpty,
          label: Text('${list.length}'),
          child: const Icon(Icons.notifications_outlined),
        ),
      ),
    );
  }
}

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi')),
      body: DataView<List<Reminder>>(
        load: () => Db.i.reminders(Session.user!.id),
        builder: (context, list) => list.isEmpty
            ? const EmptyState(
                Icons.notifications_none, 'Belum ada pengingat.')
            : ListView(padding: const EdgeInsets.all(16), children: [
                for (final r in list)
                  SoftCard(
                    onTap: () => openPage(
                        context, OrderDetailPage(orderId: r.order.id)),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.notifications_active_outlined,
                          color: r.urgent ? Colors.red : null),
                      title: Text(r.title),
                      subtitle: Text(r.message),
                    ),
                  ),
              ]),
      ),
    );
  }
}
