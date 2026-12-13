import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

class LocalStore {
  LocalStore._(this.box);

  static const String boxName = 'ai_lingo_learning';
  static const String keyName = 'ai_lingo_hive_key';
  static const String tempBoxName = 'ai_lingo_session';

  final Box<String> box;

  static Future<LocalStore> open() async {
    await Hive.initFlutter();
    final key = await loadKey();
    if (key == null) {
      await Hive.deleteBoxFromDisk(tempBoxName);
      return LocalStore._(
        await Hive.openBox<String>(
          tempBoxName,
          encryptionCipher: HiveAesCipher(Hive.generateSecureKey()),
        ),
      );
    }
    final cipher = HiveAesCipher(key);
    try {
      return LocalStore._(
        await Hive.openBox<String>(boxName, encryptionCipher: cipher),
      );
    } catch (e) {
      await Hive.deleteBoxFromDisk(boxName);
      return LocalStore._(
        await Hive.openBox<String>(boxName, encryptionCipher: cipher),
      );
    }
  }

  static Future<List<int>?> loadKey() async {
    const secure = FlutterSecureStorage();
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final stored = await secure.read(key: keyName);
        if (stored != null) return base64Url.decode(stored);
        final fresh = Hive.generateSecureKey();
        await secure.write(key: keyName, value: base64UrlEncode(fresh));
        return fresh;
      } catch (e) {
        continue;
      }
    }
    return null;
  }

  Map<String, dynamic>? readMap(String key) {
    final raw = box.get(key);
    if (raw == null) return null;
    try {
      final data = jsonDecode(raw);
      return data is Map<String, dynamic> ? data : null;
    } catch (e) {
      return null;
    }
  }

  List<Map<String, dynamic>> readList(String key) {
    final raw = box.get(key);
    if (raw == null) return [];
    try {
      final data = jsonDecode(raw);
      if (data is! List) return [];
      return data.whereType<Map<String, dynamic>>().toList();
    } catch (e) {
      return [];
    }
  }

  Iterable<String> get keys => box.keys.whereType<String>();

  Future<void> write(String key, Object value) {
    return box.put(key, jsonEncode(value));
  }
}
