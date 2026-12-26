import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../db.dart';
import '../models.dart';
import '../session.dart';
import '../widgets.dart';

class ItemFormPage extends StatefulWidget {
  const ItemFormPage({super.key, this.item});

  /// null berarti tambah barang baru.
  final Item? item;

  @override
  State<ItemFormPage> createState() => _ItemFormPageState();
}

class _ItemFormPageState extends State<ItemFormPage> {
  final _form = GlobalKey<FormState>();
  late final _nama = TextEditingController(text: widget.item?.nama);
  late final _harga =
      TextEditingController(text: widget.item?.harga.toString());
  late final _stok = TextEditingController(text: widget.item?.stok.toString());
  late final _deskripsi =
      TextEditingController(text: widget.item?.deskripsi);
  late String _kategori = widget.item?.kategori ?? categories.first;
  late String? _foto = widget.item?.foto;

  @override
  void dispose() {
    for (final c in [_nama, _harga, _stok, _deskripsi]) {
      c.dispose();
    }
    super.dispose();
  }

  Item _build() => Item(
        id: widget.item?.id,
        nama: _nama.text.trim(),
        kategori: _kategori,
        harga: int.tryParse(_harga.text) ?? 0,
        stok: int.tryParse(_stok.text) ?? 0,
        deskripsi: _deskripsi.text.trim(),
        foto: _foto,
        ikon: widget.item?.ikon ?? '',
      );

  Future<void> _pick(ImageSource source) async {
    try {
      final name = await Photos.pick(source);
      if (name != null && mounted) setState(() => _foto = name);
    } catch (e) {
      if (mounted) showMessage(context, 'Gagal mengambil foto: $e');
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    try {
      await Db.i.saveItem(_build());
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) showMessage(context, '$e');
    }
  }

  Widget _field(TextEditingController c, String label,
      {bool number = false, int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        maxLines: lines,
        keyboardType: number ? TextInputType.number : null,
        inputFormatters:
            number ? [FilteringTextInputFormatter.digitsOnly] : null,
        decoration: InputDecoration(labelText: label),
        validator: (v) {
          final value = (v ?? '').trim();
          if (value.isEmpty) return '$label wajib diisi';
          if (number && int.tryParse(value) == null) return 'Angka tidak valid';
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.item == null ? 'Tambah Barang' : 'Ubah Barang')),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(height: 200, child: ItemImage(_build())),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                TextButton.icon(
                    onPressed: () => _pick(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Galeri')),
                TextButton.icon(
                    onPressed: () => _pick(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Kamera')),
              ]),
              _field(_nama, 'Nama barang'),
              const Text('Kategori'),
              Wrap(spacing: 8, children: [
                for (final c in categories)
                  ChoiceChip(
                    label: Text(c),
                    selected: _kategori == c,
                    onSelected: (_) => setState(() => _kategori = c),
                  ),
              ]),
              const SizedBox(height: 12),
              _field(_harga, 'Harga per hari (Rp)', number: true),
              _field(_stok, 'Stok', number: true),
              _field(_deskripsi, 'Deskripsi', lines: 4),
              FilledButton(onPressed: _save, child: const Text('Simpan')),
            ],
          ),
        ),
      ),
    );
  }
}
