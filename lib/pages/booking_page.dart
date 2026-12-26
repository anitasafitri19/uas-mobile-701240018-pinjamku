import 'package:flutter/material.dart';

import '../db.dart';
import '../models.dart';
import '../session.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets.dart';
import 'cart_page.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key, required this.item});

  final Item item;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime? _start, _end;
  int _qty = 1;
  bool _busy = false;

  Future<void> _pickStart() async {
    final now = today();
    final picked = await showDatePicker(
      context: context,
      initialDate: _start ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _start = picked;
      final end = _end;
      if (end != null &&
          (end.isBefore(picked) ||
              rentalDays(picked, end) > maxRentalDays)) {
        _end = null;
      }
    });
  }

  Future<void> _pickEnd() async {
    final start = _start;
    if (start == null) {
      showMessage(context, 'Pilih tanggal mulai dulu.');
      return;
    }
    final picked = await showDatePicker(
      context: context,
      initialDate: _end ?? start,
      firstDate: start,
      lastDate: DateTime(
          start.year, start.month, start.day + maxRentalDays - 1),
    );
    if (picked != null && mounted) setState(() => _end = picked);
  }

  Future<void> _add({required bool openCart}) async {
    setState(() => _busy = true);
    try {
      await Db.i.addToCart(
          Session.user!.id, widget.item.id!, _qty, _start!, _end!);
      if (!mounted) return;
      showMessage(context, 'Ditambahkan ke keranjang.');
      if (openCart) {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const CartPage()));
      } else {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      showMessage(context, '$e');
      setState(() => _busy = false);
    }
  }

  Widget _dateTile(String label, DateTime? value, VoidCallback onTap) =>
      SoftCard(
        onTap: onTap,
        child: Row(children: [
          const Icon(Icons.calendar_month_outlined, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text(value == null ? 'Pilih' : formatDate(value),
              style: const TextStyle(fontWeight: FontWeight.w700)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final start = _start, end = _end;
    final ready = start != null && end != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Pemesanan')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        SoftCard(
          child: Row(children: [
            SizedBox(width: 64, height: 64, child: ItemImage(item, iconSize: 32)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.nama,
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text('${rupiah(item.harga)}/hari'),
                ],
              ),
            ),
          ]),
        ),
        _dateTile('Tanggal mulai', start, _pickStart),
        _dateTile('Tanggal selesai', end, _pickEnd),
        if (ready)
          DataView<int>(
            load: () => Db.i.available(item.id!, start, end),
            builder: (context, free) {
              final enough = _qty <= free;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SoftCard(
                    child: Row(children: [
                      Expanded(child: Text('Jumlah (tersisa $free)')),
                      IconButton(
                          onPressed:
                              _qty > 1 ? () => setState(() => _qty--) : null,
                          icon: const Icon(Icons.remove_circle_outline)),
                      Text('$_qty',
                          style:
                              const TextStyle(fontWeight: FontWeight.w800)),
                      IconButton(
                          onPressed: _qty < free
                              ? () => setState(() => _qty++)
                              : null,
                          icon: const Icon(Icons.add_circle_outline)),
                    ]),
                  ),
                  SoftCard(
                    child: Column(children: [
                      PriceRow('Durasi', '${rentalDays(start, end)} hari'),
                      PriceRow('${rupiah(item.harga)} x $_qty unit',
                          '${rupiah(item.harga * _qty)}/hari'),
                      const Divider(),
                      PriceRow('Subtotal',
                          rupiah(rentalPrice(item.harga, _qty, start, end)),
                          bold: true),
                    ]),
                  ),
                  if (!enough)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text('Stok tidak cukup pada tanggal tersebut.',
                          style: TextStyle(color: Colors.red)),
                    ),
                  FilledButton(
                    onPressed: enough && !_busy
                        ? () => _add(openCart: true)
                        : null,
                    child: const Text('Sewa Sekarang'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: enough && !_busy
                        ? () => _add(openCart: false)
                        : null,
                    child: const Text('Tambah ke Keranjang'),
                  ),
                ],
              );
            },
          ),
      ]),
    );
  }
}
