import 'package:flutter/material.dart';

import 'db.dart';
import 'models.dart';
import 'pages/detail_page.dart';
import 'session.dart';
import 'theme.dart';
import 'utils.dart';

/// FutureBuilder sederhana yang memuat ulang saat data berubah.
class DataView<T> extends StatefulWidget {
  const DataView({super.key, required this.load, required this.builder});

  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<DataView<T>> createState() => _DataViewState<T>();
}

class _DataViewState<T> extends State<DataView<T>> {
  T? _data;
  Object? _error;
  bool _loaded = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    dataVersion.addListener(_reload);
    _reload();
  }

  @override
  void didUpdateWidget(DataView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _reload();
  }

  @override
  void dispose() {
    dataVersion.removeListener(_reload);
    super.dispose();
  }

  Future<void> _reload() async {
    final request = ++_request;
    try {
      final data = await widget.load();
      if (!mounted || request != _request) return;
      setState(() {
        _data = data;
        _loaded = true;
        _error = null;
      });
    } catch (e) {
      if (!mounted || request != _request) return;
      setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return EmptyState(Icons.error_outline, 'Gagal memuat data: $_error');
    }
    if (!_loaded) return const Center(child: CircularProgressIndicator());
    return widget.builder(context, _data as T);
  }
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<bool> confirm(BuildContext context, String message) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Konfirmasi'),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Tidak')),
        FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya')),
      ],
    ),
  );
  return ok ?? false;
}

void openPage(BuildContext context, Widget page) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

class EmptyState extends StatelessWidget {
  const EmptyState(this.icon, this.message, {super.key});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 56, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted)),
        ]),
      ),
    );
  }
}

class SoftCard extends StatelessWidget {
  const SoftCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }
}

/// Baris label - nilai untuk rincian biaya.
class PriceRow extends StatelessWidget {
  const PriceRow(this.label, this.value, {super.key, this.bold = false});

  final String label, value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
      color: bold ? AppColors.primary : AppColors.text,
      fontSize: bold ? 16 : 14,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Text(label, style: style)),
        const SizedBox(width: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 180),
          child: Text(value, style: style, textAlign: TextAlign.right),
        ),
      ]),
    );
  }
}

const _icons = <String, IconData>{
  'calculate': Icons.calculate_outlined,
  'tablet': Icons.tablet_mac,
  'laptop': Icons.laptop_mac,
  'videocam': Icons.videocam_outlined,
  'print': Icons.print_outlined,
  'speaker': Icons.speaker_outlined,
  'mouse': Icons.mouse_outlined,
  'mic': Icons.mic_none,
  'tripod': Icons.camera_outdoor,
  'checkroom': Icons.checkroom,
  'school': Icons.school_outlined,
  'science': Icons.science_outlined,
  'straighten': Icons.straighten,
  'build': Icons.build_outlined,
  'work': Icons.work_outline,
  'camera': Icons.photo_camera_outlined,
  'headset': Icons.headset_mic_outlined,
};

const categoryIcons = <IconData>[
  Icons.menu_book_outlined,
  Icons.devices_outlined,
  Icons.co_present_outlined,
  Icons.school_outlined,
  Icons.science_outlined,
  Icons.backpack_outlined,
];

class ItemImage extends StatelessWidget {
  const ItemImage(this.item, {super.key, this.iconSize = 48});

  final Item item;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final index = categories.indexOf(item.kategori);
    final icon = _icons[item.ikon] ??
        (index < 0 ? Icons.inventory_2_outlined : categoryIcons[index]);
    final placeholder = Container(
      color: AppColors.soft,
      alignment: Alignment.center,
      child: Icon(icon, size: iconSize, color: AppColors.primary),
    );
    final foto = item.foto;
    if (foto != null && foto.startsWith('assets/')) {
      return Container(
        color: Colors.white,
        width: double.infinity,
        height: double.infinity,
        child: Image.asset(
          foto,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => placeholder,
        ),
      );
    }
    final bytes = foto == null ? null : Photos.bytes(foto);
    if (bytes == null) return placeholder;
    return Image.memory(
      bytes,
      gaplessPlayback: true,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }
}

class ProductGrid extends StatelessWidget {
  const ProductGrid(this.items, {super.key, this.shrink = false});

  final List<Item> items;

  /// true jika grid berada di dalam daftar lain yang bisa di-scroll.
  final bool shrink;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: shrink,
      physics: shrink ? const NeverScrollableScrollPhysics() : null,
      padding: shrink ? EdgeInsets.zero : const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisExtent: 250,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => openPage(context, DetailPage(itemId: item.id!)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: ItemImage(item)),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.nama,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('${rupiah(item.harga)}/hari',
                          style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(
                        item.tersedia > 0
                            ? 'Tersedia ${item.tersedia} unit'
                            : 'Habis hari ini',
                        style: TextStyle(
                            fontSize: 12,
                            color: item.tersedia > 0
                                ? AppColors.muted
                                : Colors.red),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      OrderStatus.menunggu => const Color(0xFFB86E00),
      OrderStatus.disetujui => const Color(0xFF1565C0),
      OrderStatus.disewa => AppColors.primary,
      OrderStatus.selesai => const Color(0xFF2E7D32),
      _ => const Color(0xFFC62828),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(status,
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
