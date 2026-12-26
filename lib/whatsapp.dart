import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models.dart';
import 'utils.dart';
import 'widgets.dart';

const adminPhone = '0823-6104-6271';
const _adminWa = '6282361046271';

/// Membuka WhatsApp admin berisi pesan konfirmasi pembayaran.
Future<void> confirmToAdmin(BuildContext context, List<Order> orders) async {
  if (orders.isEmpty) return;
  final total = orders.fold<int>(0, (s, o) => s + o.total);
  final detail = orders
      .map((o) => '- ${o.code}: ${o.summary}\n'
          '  ${formatDate(o.start)} s/d ${formatDate(o.end)}\n'
          '  ${rupiah(o.total)} (${o.metode})')
      .join('\n');
  final text = 'Halo Admin PINJAMKU, saya ingin konfirmasi pembayaran.\n\n'
      'Nama: ${orders.first.penyewa}\n'
      'NIM: ${orders.first.nim}\n\n'
      '$detail\n\n'
      'Total: ${rupiah(total)}';
  final url =
      Uri.parse('https://wa.me/$_adminWa?text=${Uri.encodeComponent(text)}');

  var opened = false;
  try {
    opened = await launchUrl(url, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    showMessage(context, 'WhatsApp gagal dibuka. Hubungi admin: $adminPhone');
  }
}
