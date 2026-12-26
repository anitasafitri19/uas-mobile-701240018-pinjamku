import 'utils.dart';

const categories = [
  'Perlengkapan Belajar',
  'Elektronik',
  'Perlengkapan Presentasi',
  'Perlengkapan Kuliah',
  'Perlengkapan Praktik',
  'Perlengkapan Lainnya',
];

class OrderStatus {
  static const menunggu = 'Menunggu';
  static const disetujui = 'Disetujui';
  static const disewa = 'Sedang Disewa';
  static const selesai = 'Selesai';
  static const dibatalkan = 'Dibatalkan';

  static const active = [menunggu, disetujui, disewa];
  static const done = [selesai, dibatalkan];

  /// Perubahan status yang diperbolehkan.
  static const next = <String, List<String>>{
    menunggu: [disetujui, dibatalkan],
    disetujui: [disewa, dibatalkan],
    disewa: [selesai],
    selesai: [],
    dibatalkan: [],
  };
}

class AppUser {
  AppUser.fromMap(Map<String, Object?> m)
      : id = m['id'] as int,
        nama = m['nama'] as String,
        nim = m['nim'] as String,
        email = m['email'] as String,
        noHp = m['no_hp'] as String,
        isAdmin = m['is_admin'] == 1;

  final int id;
  final String nama, nim, email, noHp;
  final bool isAdmin;
}

class Item {
  Item({
    this.id,
    required this.nama,
    required this.kategori,
    required this.harga,
    required this.deskripsi,
    required this.stok,
    this.foto,
    this.ikon = '',
    this.tersedia = 0,
  });

  factory Item.fromMap(Map<String, Object?> m, {int used = 0}) {
    final stok = m['stok'] as int;
    final free = stok - used;
    return Item(
      id: m['id'] as int,
      nama: m['nama'] as String,
      kategori: m['kategori'] as String,
      harga: m['harga'] as int,
      deskripsi: m['deskripsi'] as String,
      stok: stok,
      foto: m['foto'] as String?,
      ikon: m['ikon'] as String,
      tersedia: free < 0 ? 0 : free,
    );
  }

  final int? id;
  final String nama, kategori, deskripsi, ikon;
  final int harga, stok;
  final String? foto;

  /// Unit yang masih bebas hari ini.
  final int tersedia;

  Map<String, Object?> toMap() => {
        'nama': nama,
        'kategori': kategori,
        'harga': harga,
        'deskripsi': deskripsi,
        'stok': stok,
        'foto': foto,
        'ikon': ikon,
      };
}

class CartLine {
  CartLine({
    required this.id,
    required this.item,
    required this.qty,
    required this.start,
    required this.end,
  });

  final int id, qty;
  final Item item;
  final DateTime start, end;

  int get days => rentalDays(start, end);
  int get subtotal => rentalPrice(item.harga, qty, start, end);
  bool get expired => start.isBefore(today());

  /// Barang dengan periode sama digabung menjadi satu pesanan.
  String get period => '${toKey(start)}|${toKey(end)}';
}

class OrderItem {
  OrderItem.fromMap(Map<String, Object?> m)
      : nama = m['nama'] as String,
        harga = m['harga'] as int,
        qty = m['qty'] as int;

  final String nama;
  final int harga, qty;
}

class Order {
  Order.fromMap(Map<String, Object?> m, this.items)
      : id = m['id'] as int,
        start = fromKey(m['start_date'] as String),
        end = fromKey(m['end_date'] as String),
        status = m['status'] as String,
        metode = m['metode'] as String,
        catatan = m['catatan'] as String,
        biayaLayanan = m['biaya_layanan'] as int,
        total = m['total'] as int,
        createdAt = DateTime.parse(m['created_at'] as String),
        penyewa = m['penyewa'] as String,
        nim = m['nim'] as String;

  final int id, biayaLayanan, total;
  final DateTime start, end, createdAt;
  final String status, metode, catatan, penyewa, nim;
  final List<OrderItem> items;

  String get code => 'PJM-${id.toString().padLeft(5, '0')}';
  int get days => rentalDays(start, end);
  String get summary => items.map((e) => '${e.nama} x${e.qty}').join(', ');
}

class Reminder {
  Reminder(this.order, this.title, this.message, {this.urgent = false});

  final Order order;
  final String title, message;
  final bool urgent;
}

/// Pengingat pengambilan dan pengembalian barang.
Reminder? reminderFor(Order o) {
  final now = today();
  if (o.status == OrderStatus.disewa) {
    final left = daysBetween(now, o.end);
    if (left < 0) {
      return Reminder(o, 'Terlambat ${-left} hari',
          'Segera kembalikan ${o.summary}.',
          urgent: true);
    }
    if (left == 0) {
      return Reminder(o, 'Kembalikan hari ini',
          '${o.summary} jatuh tempo hari ini.',
          urgent: true);
    }
    if (left <= 2) {
      return Reminder(o, 'Pengembalian $left hari lagi',
          '${o.summary}, paling lambat ${formatDate(o.end)}.',
          urgent: left == 1);
    }
  }
  if (o.status == OrderStatus.disetujui && daysBetween(now, o.start) <= 1) {
    return Reminder(o, 'Pesanan siap diambil',
        '${o.summary}, mulai sewa ${formatDate(o.start)}.');
  }
  return null;
}
