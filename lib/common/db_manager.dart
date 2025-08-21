import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/profile.dart';
import 'encrypt_utils.dart';

class DBManager {
  static const int _VERSION = 1;
  static const String _DB_NAME = "profile.db";
  static Database? _db;

  static const String _profileTable =
      'CREATE TABLE user_data (id INTEGER PRIMARY KEY, user_id TEXT UNIQUE, config_key TEXT, config_value TEXT)';

  static const String KEY_PROFILE = "profile";

  /// 初始化数据库
  static init() async {
    String dbPath = await getDatabasesPath();
    String path = join(dbPath, _DB_NAME);
    _db = await openDatabase(path, version: _VERSION, onCreate: _onCreate);
  }

  static _onCreate(Database db, int version) async {
    await db.execute(_profileTable);
  }

  /// 保存 Profile（只保存一份）
  static Future<int?> saveProfile(Profile profile) async {
    if (_db == null) return 0;
    const String userId = "default"; // 固定 ID
    String jsonStr = jsonEncode(profile.toJson());
    String encrypted = _encode(jsonStr);

    int? count = await _db?.rawUpdate(
        'UPDATE user_data SET config_value = ? WHERE user_id = ? and config_key = ?',
        [encrypted, userId, KEY_PROFILE]);

    if (count == 0) {
      return await _db?.insert('user_data', {
        'user_id': userId,
        'config_key': KEY_PROFILE,
        'config_value': encrypted
      });
    }
    return count;
  }

  /// 获取 Profile（只取一份）
  static Future<Profile?> getProfile() async {
    if (_db == null) return null;
    const String userId = "default"; // 固定 ID
    List<Map<String, Object?>>? list = await _db?.rawQuery(
        "SELECT * FROM user_data WHERE user_id = ? AND config_key = ?",
        [userId, KEY_PROFILE]);

    if (list != null && list.isNotEmpty) {
      try {
        String decrypted = _decode(list[0]['config_value'] as String);
        return Profile.fromJson(jsonDecode(decrypted));
      } catch (e) {
        print("Profile decode error: $e");
        return null;
      }
    }
    return null;
  }


  /// 删除 Profile
  static Future<bool> removeProfile(String userId) async {
    int? count = await _db?.rawDelete(
        'DELETE FROM user_data WHERE user_id = ? AND config_key = ?',
        [userId, KEY_PROFILE]);
    return (count ?? 0) > 0;
  }

  /// 加密存储
  static String _encode(String data) {
    return EncryptUtils.encrypt(base64.encode(utf8.encode(data)));
  }

  /// 解密读取
  static String _decode(String data) {
    try {
      return utf8.decode(base64.decode(EncryptUtils.decrypt(data)));
    } catch (e) {
      print("Decrypt error: $e");
      return utf8.decode(base64.decode(data));
    }
  }
}
