import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'db.dart';
import 'models.dart';

/// Tab navigasi bawah dan filter kategori yang dipakai lintas halaman.
final tabIndex = ValueNotifier<int>(0);
final selectedCategory = ValueNotifier<String?>(null);

class Session {
  static const _key = 'user_id';
  static AppUser? user;

  static Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_key);
    user = id == null ? null : await Db.i.userById(id);
  }

  static Future<void> signIn(AppUser value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, value.id);
    user = value;
    tabIndex.value = 0;
    selectedCategory.value = null;
  }

  static Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    user = null;
  }
}

/// Foto disimpan sebagai teks base64 di database (jalan di Android, iOS, web).
class Photos {
  static final _cache = <String, Uint8List>{};

  /// null jika data foto rusak.
  static Uint8List? bytes(String data) {
    try {
      return _cache[data] ??= base64Decode(data);
    } on FormatException {
      return null;
    }
  }

  static Future<String?> pick(ImageSource source) async {
    final picked = await ImagePicker().pickImage(
        source: source, maxWidth: 800, maxHeight: 800, imageQuality: 70);
    if (picked == null) return null;
    final data = await picked.readAsBytes();
    if (data.length > 1000000) {
      throw AppException('Ukuran foto terlalu besar (maksimal 1 MB).');
    }
    return base64Encode(data);
  }
}
