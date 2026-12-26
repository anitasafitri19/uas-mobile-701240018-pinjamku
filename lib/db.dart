import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'models.dart';
import 'seed.dart';
import 'utils.dart';

/// Dinaikkan setiap data berubah supaya semua halaman memuat ulang.
final dataVersion = ValueNotifier<int>(0);
void notifyDataChanged() => dataVersion.value++;

class AppException implements Exception {
  AppException(this.message);
  final String message;
  @override
  String toString() => message;
}

class Db {
  Db._();
  static final i = Db._();

  Future<Database>? _db;
  Future<Database> get db => _db ??= _open();

  Future<Database> _open() async {
    // Di web, SQLite disimpan di IndexedDB browser.
    final factory = kIsWeb ? databaseFactoryFfiWeb : databaseFactory;
    final path = kIsWeb
        ? 'pinjamku.db'
        : p.join(await getDatabasesPath(), 'pinjamku.db');
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onConfigure: (d) => d.execute('PRAGMA foreign_keys = ON'),
        onCreate: _create,
        onUpgrade: _upgrade,
      ),
    );
  }

  /// Memasang nama dan foto baru pada data lama yang belum diberi foto.
  Future<void> _upgrade(Database d, int from, int to) async {
    for (var n = 0; n < seedItems.length; n++) {
      final s = seedItems[n];
      await d.update(
          'items', {'nama': s[0], 'deskripsi': s[5], 'foto': s[6]},
          where: 'nama = ? AND foto IS NULL', whereArgs: [oldSeedNames[n]]);
    }
  }

  Future<void> _create(Database d, int version) async {
    await d.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        nim TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        no_hp TEXT NOT NULL,
        password TEXT NOT NULL,
        salt TEXT NOT NULL,
        is_admin INTEGER NOT NULL DEFAULT 0
      )''');
    await d.execute('''
      CREATE TABLE items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        kategori TEXT NOT NULL,
        harga INTEGER NOT NULL,
        deskripsi TEXT NOT NULL,
        stok INTEGER NOT NULL,
        foto TEXT,
        ikon TEXT NOT NULL DEFAULT '',
        aktif INTEGER NOT NULL DEFAULT 1
      )''');
    await d.execute('''
      CREATE TABLE cart(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL REFERENCES users(id),
        item_id INTEGER NOT NULL REFERENCES items(id),
        qty INTEGER NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL
      )''');
    await d.execute('''
      CREATE TABLE orders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL REFERENCES users(id),
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        status TEXT NOT NULL,
        metode TEXT NOT NULL,
        catatan TEXT NOT NULL,
        biaya_layanan INTEGER NOT NULL,
        total INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )''');
    await d.execute('''
      CREATE TABLE order_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL REFERENCES orders(id),
        item_id INTEGER NOT NULL REFERENCES items(id),
        nama TEXT NOT NULL,
        harga INTEGER NOT NULL,
        qty INTEGER NOT NULL
      )''');

    for (final s in seedItems) {
      await d.insert('items', {
        'nama': s[0],
        'kategori': categories[s[1] as int],
        'harga': s[2],
        'stok': s[3],
        'ikon': s[4],
        'deskripsi': s[5],
        'foto': s[6],
      });
    }
    // Akun admin demo untuk CRUD barang dan persetujuan pesanan.
    final salt = _newSalt();
    await d.insert('users', {
      'nama': 'Admin PINJAMKU',
      'nim': '-',
      'email': 'admin@pinjamku.id',
      'no_hp': '-',
      'salt': salt,
      'password': _hash('admin123', salt),
      'is_admin': 1,
    });
  }

  // ---------- Pengguna ----------

  String _newSalt() {
    final r = Random.secure();
    return base64Url.encode(List.generate(16, (_) => r.nextInt(256)));
  }

  String _hash(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  Future<AppUser> register({
    required String nama,
    required String nim,
    required String email,
    required String noHp,
    required String password,
  }) async {
    final d = await db;
    final mail = email.trim().toLowerCase();
    final used = await d.query('users', where: 'email = ?', whereArgs: [mail]);
    if (used.isNotEmpty) throw AppException('Email sudah terdaftar.');
    final salt = _newSalt();
    final id = await d.insert('users', {
      'nama': nama.trim(),
      'nim': nim.trim(),
      'email': mail,
      'no_hp': noHp.trim(),
      'salt': salt,
      'password': _hash(password, salt),
    });
    return (await userById(id))!;
  }

  Future<AppUser> login(String email, String password) async {
    final d = await db;
    final rows = await d.query('users',
        where: 'email = ?', whereArgs: [email.trim().toLowerCase()]);
    if (rows.isEmpty ||
        rows.first['password'] !=
            _hash(password, rows.first['salt'] as String)) {
      throw AppException('Email atau kata sandi salah.');
    }
    return AppUser.fromMap(rows.first);
  }

  Future<AppUser?> userById(int id) async {
    final rows =
        await (await db).query('users', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<void> updateUser(int id, String nama, String nim, String noHp) async {
    await (await db).update('users', {'nama': nama, 'nim': nim, 'no_hp': noHp},
        where: 'id = ?', whereArgs: [id]);
    notifyDataChanged();
  }

  // ---------- Barang ----------

  /// Jumlah unit terpakai hari ini per barang.
  Future<Map<int, int>> _usedToday(DatabaseExecutor e) async {
    final now = toKey(today());
    final rows = await e.rawQuery('''
      SELECT oi.item_id AS item_id, SUM(oi.qty) AS used
      FROM order_items oi JOIN orders o ON o.id = oi.order_id
      WHERE o.status IN (?, ?, ?) AND o.start_date <= ?
        AND (o.end_date >= ? OR o.status = ?)
      GROUP BY oi.item_id
    ''', [...OrderStatus.active, now, now, OrderStatus.disewa]);
    return {for (final r in rows) r['item_id'] as int: r['used'] as int};
  }

  Future<List<Item>> items({String query = '', String? kategori}) async {
    final d = await db;
    final where = <String>['aktif = 1'];
    final args = <Object>[];
    if (query.trim().isNotEmpty) {
      where.add('nama LIKE ?');
      args.add('%${query.trim()}%');
    }
    if (kategori != null) {
      where.add('kategori = ?');
      args.add(kategori);
    }
    final rows = await d.query('items',
        where: where.join(' AND '),
        whereArgs: args,
        orderBy: 'nama COLLATE NOCASE');
    final used = await _usedToday(d);
    return [
      for (final r in rows) Item.fromMap(r, used: used[r['id']] ?? 0),
    ];
  }

  Future<Item?> item(int id) async {
    final d = await db;
    final rows =
        await d.query('items', where: 'id = ? AND aktif = 1', whereArgs: [id]);
    if (rows.isEmpty) return null;
    final used = await _usedToday(d);
    return Item.fromMap(rows.first, used: used[id] ?? 0);
  }

  Future<void> saveItem(Item item) async {
    final d = await db;
    if (item.id == null) {
      await d.insert('items', item.toMap());
    } else {
      await d.update('items', item.toMap(),
          where: 'id = ?', whereArgs: [item.id]);
    }
    notifyDataChanged();
  }

  /// Hapus lunak agar riwayat transaksi tetap utuh.
  Future<void> deleteItem(int id) async {
    final d = await db;
    await d.transaction((t) async {
      final running = await t.rawQuery('''
        SELECT 1 FROM order_items oi JOIN orders o ON o.id = oi.order_id
        WHERE oi.item_id = ? AND o.status IN (?, ?, ?) LIMIT 1
      ''', [id, ...OrderStatus.active]);
      if (running.isNotEmpty) {
        throw AppException('Barang masih ada di pesanan aktif.');
      }
      await t.delete('cart', where: 'item_id = ?', whereArgs: [id]);
      await t.update('items', {'aktif': 0}, where: 'id = ?', whereArgs: [id]);
    });
    notifyDataChanged();
  }

  // ---------- Ketersediaan ----------

  /// Sisa unit pada rentang tanggal (memakai hari yang paling padat).
  Future<int> available(int itemId, DateTime start, DateTime end,
      [DatabaseExecutor? executor]) async {
    final e = executor ?? await db;
    final found = await e
        .query('items', where: 'id = ? AND aktif = 1', whereArgs: [itemId]);
    if (found.isEmpty) return 0;
    final rows = await e.rawQuery('''
      SELECT oi.qty AS qty, o.start_date AS s, o.end_date AS e, o.status AS st
      FROM order_items oi JOIN orders o ON o.id = oi.order_id
      WHERE oi.item_id = ? AND o.status IN (?, ?, ?)
    ''', [itemId, ...OrderStatus.active]);

    var peak = 0;
    final now = today();
    for (var n = 0; n < rentalDays(start, end); n++) {
      final day = DateTime(start.year, start.month, start.day + n);
      var used = 0;
      for (final r in rows) {
        final from = fromKey(r['s'] as String);
        var to = fromKey(r['e'] as String);
        // Barang yang belum dikembalikan masih dianggap terpakai.
        if (r['st'] == OrderStatus.disewa && to.isBefore(now)) to = now;
        if (!day.isBefore(from) && !day.isAfter(to)) used += r['qty'] as int;
      }
      peak = max(peak, used);
    }
    return max(0, (found.first['stok'] as int) - peak);
  }

  // ---------- Keranjang ----------

  Future<List<CartLine>> cart(int userId) async {
    final d = await db;
    final rows = await d.query('cart',
        where: 'user_id = ?', whereArgs: [userId], orderBy: 'start_date, id');
    final lines = <CartLine>[];
    for (final r in rows) {
      final product = await item(r['item_id'] as int);
      if (product == null) continue;
      lines.add(CartLine(
        id: r['id'] as int,
        item: product,
        qty: r['qty'] as int,
        start: fromKey(r['start_date'] as String),
        end: fromKey(r['end_date'] as String),
      ));
    }
    return lines;
  }

  Future<void> addToCart(
      int userId, int itemId, int qty, DateTime start, DateTime end) async {
    final d = await db;
    await d.transaction((t) async {
      final same = await t.query('cart',
          where:
              'user_id = ? AND item_id = ? AND start_date = ? AND end_date = ?',
          whereArgs: [userId, itemId, toKey(start), toKey(end)]);
      final total = qty + (same.isEmpty ? 0 : same.first['qty'] as int);
      final free = await available(itemId, start, end, t);
      if (total > free) {
        throw AppException('Stok tidak cukup. Tersisa $free unit.');
      }
      if (same.isEmpty) {
        await t.insert('cart', {
          'user_id': userId,
          'item_id': itemId,
          'qty': total,
          'start_date': toKey(start),
          'end_date': toKey(end),
        });
      } else {
        await t.update('cart', {'qty': total},
            where: 'id = ?', whereArgs: [same.first['id']]);
      }
    });
    notifyDataChanged();
  }

  Future<void> removeCartLine(int id) async {
    await (await db).delete('cart', where: 'id = ?', whereArgs: [id]);
    notifyDataChanged();
  }

  // ---------- Pesanan ----------

  Future<int> _insertOrder(DatabaseExecutor t, int userId,
      List<CartLine> lines, String metode, String catatan) async {
    for (final l in lines) {
      if (l.expired) {
        throw AppException(
            'Tanggal sewa ${l.item.nama} sudah lewat. Hapus lalu pesan ulang.');
      }
    }
    final subtotal = lines.fold<int>(0, (sum, l) => sum + l.subtotal);
    final orderId = await t.insert('orders', {
      'user_id': userId,
      'start_date': toKey(lines.first.start),
      'end_date': toKey(lines.first.end),
      'status': OrderStatus.menunggu,
      'metode': metode,
      'catatan': catatan.trim(),
      'biaya_layanan': serviceFee,
      'total': subtotal + serviceFee,
      'created_at': DateTime.now().toIso8601String(),
    });
    for (final l in lines) {
      final free = await available(l.item.id!, l.start, l.end, t);
      if (l.qty > free) {
        throw AppException('Stok ${l.item.nama} tersisa $free unit.');
      }
      await t.insert('order_items', {
        'order_id': orderId,
        'item_id': l.item.id,
        'nama': l.item.nama,
        'harga': l.item.harga,
        'qty': l.qty,
      });
    }
    return orderId;
  }

  /// Satu pesanan per periode sewa. Gagal satu, semua dibatalkan.
  Future<List<int>> checkout(int userId, String metode, String catatan) async {
    final lines = await cart(userId);
    if (lines.isEmpty) throw AppException('Keranjang masih kosong.');
    final groups = <String, List<CartLine>>{};
    for (final l in lines) {
      groups.putIfAbsent(l.period, () => []).add(l);
    }
    final d = await db;
    final ids = <int>[];
    await d.transaction((t) async {
      for (final group in groups.values) {
        ids.add(await _insertOrder(t, userId, group, metode, catatan));
      }
      await t.delete('cart', where: 'user_id = ?', whereArgs: [userId]);
    });
    notifyDataChanged();
    return ids;
  }

  /// [userId] null berarti semua pesanan (admin).
  Future<List<Order>> orders({int? userId, List<String>? statuses}) async {
    final d = await db;
    final where = <String>[];
    final args = <Object>[];
    if (userId != null) {
      where.add('o.user_id = ?');
      args.add(userId);
    }
    if (statuses != null) {
      where.add('o.status IN (${List.filled(statuses.length, '?').join(',')})');
      args.addAll(statuses);
    }
    final rows = await d.rawQuery('''
      SELECT o.*, u.nama AS penyewa, u.nim AS nim
      FROM orders o JOIN users u ON u.id = o.user_id
      ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}
      ORDER BY o.id DESC
    ''', args);
    final result = <Order>[];
    for (final r in rows) {
      final lines = await d
          .query('order_items', where: 'order_id = ?', whereArgs: [r['id']]);
      result.add(Order.fromMap(r, lines.map(OrderItem.fromMap).toList()));
    }
    return result;
  }

  Future<void> updateStatus(int orderId, String status) async {
    final d = await db;
    await d.transaction((t) async {
      final rows =
          await t.query('orders', where: 'id = ?', whereArgs: [orderId]);
      if (rows.isEmpty ||
          !OrderStatus.next[rows.first['status']]!.contains(status)) {
        throw AppException('Status pesanan sudah berubah.');
      }
      await t.update('orders', {'status': status},
          where: 'id = ?', whereArgs: [orderId]);
    });
    notifyDataChanged();
  }

  Future<List<Reminder>> reminders(int userId) async {
    final list = await orders(userId: userId, statuses: OrderStatus.active);
    return list.map(reminderFor).whereType<Reminder>().toList();
  }
}
