import 'dart:convert';

import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/models/account.dart';
import 'package:FlutterProject/models/session.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/contact.dart';
import '../models/message.dart';
import 'encrypt_utils.dart';

class DBManager {
  static const int _VERSION = 4;
  static const String _DB_NAME = "database.db";
  static Database? _db;
  static const String _userConfigSql = 'CREATE TABLE user_data (id INTEGER PRIMARY KEY, user_id TEXT, config_key TEXT, config_value TEXT)';
  static const String _messageSql = 'CREATE TABLE message (id INTEGER PRIMARY KEY, user_id TEXT, chat_id TEXT,msg_id TEXT, read_state TEXT, content TEXT, create_time INTEGER)';
  static const String _contactSql = 'CREATE TABLE contact (id INTEGER PRIMARY KEY, user_id TEXT, contact_id TEXT, content TEXT)';
  static const String _sessionSql = 'CREATE TABLE session (id INTEGER PRIMARY KEY, user_id TEXT, chat_id TEXT, content TEXT)';
  static const String _transactionSql = 'CREATE TABLE t_transaction (id INTEGER PRIMARY KEY, user_id TEXT, content TEXT)';


  static const String KEY_ACCOUNT = "Account";
  static const String KEY_GROUP_CONTACT = "group_contact";
  static const String KEY_PROFILE = "profile";


  static init() async {
    String dbPath = await getDatabasesPath();
    String path = join(dbPath, _DB_NAME);
    _db = await openDatabase(path, version: _VERSION, onCreate: _onCreate,onUpgrade: _onUpgrade);
  }

  static _onCreate(Database db, int newVersion) async {
    await db.execute(_userConfigSql);
    await db.execute(_messageSql);
    await db.execute(_contactSql);
    await db.execute(_sessionSql);
    await db.execute(_transactionSql);
  }

  static _onUpgrade(Database db, int oldVersion, int newVersion) async {
    var batch = db.batch();

    // 从版本1升级
    if (oldVersion == 1) {
      _updateTableCompanyV1toV2(batch);
      _updateTableCompanyV2toV3(batch);
    }

    // 从版本2升级
    if (oldVersion <= 2) {
      _updateTableCompanyV2toV3(batch);
    }

    // 从版本3升级到4
    if (oldVersion <= 3) {
      // 先检查列是否存在
      await _addColumnIfNotExists(db, "message", "create_time", "INTEGER");
      await _createIndexIfNotExists(db, "idx_message_create_time", "message", "create_time");
    }

    await batch.commit();
  }

  static _updateTableCompanyV1toV2(Batch batch){
    batch.execute('ALTER TABLE message ADD msg_id TEXT');
  }


  static _updateTableCompanyV2toV3(Batch batch){
    batch.execute('ALTER TABLE message ADD read_state TEXT');
  }

  static _updateTableCompanyV3toV4(Batch batch) {
    batch.execute('ALTER TABLE message ADD create_time INTEGER');
    batch.execute('CREATE INDEX idx_message_create_time ON message(create_time)');
  }
  static Future<void> _addColumnIfNotExists(Database db, String table, String column, String type) async {
    final columns = await db.rawQuery("PRAGMA table_info($table)");
    final columnExists = columns.any((c) => c['name'] == column);
    if (!columnExists) {
      await db.execute("ALTER TABLE $table ADD COLUMN $column $type");
    }
  }

  static Future<void> _createIndexIfNotExists(Database db, String indexName, String table, String column) async {
    final indexes = await db.rawQuery("PRAGMA index_list($table)");
    final indexExists = indexes.any((i) => i['name'] == indexName);
    if (!indexExists) {
      await db.execute("CREATE INDEX $indexName ON $table($column)");
    }
  }

  static Future<int?> saveUserConfig(String key,String value, String userId) async {
    Map<String,String> map = new Map();
    map["user_id"] = userId;
    map["config_key"] = key;
    map["config_value"] = _encode(value);
    int? count = await _db?.rawUpdate(
        'UPDATE user_data SET config_value = ? WHERE user_id = ? and config_key = ?',
        [map["config_value"], userId , key]);
    if (count != 1){
      return _db?.insert("user_data", map);
    }
    return count;
  }

  static Future<int?> saveAccount(Account? account) async {
    if(account == null)return 0;
    return await DBManager.saveUserConfig(DBManager.KEY_ACCOUNT, jsonEncode(account.toJson()), account.getTagAddress());
  }

  static Future<int?> saveGroupContact(String? contactId,dynamic contact) async {
    if(contactId == null)return 0;
    return await DBManager.saveUserConfig(DBManager.KEY_GROUP_CONTACT, jsonEncode(contact), contactId);
  }

  static Future<dynamic> getGroupContact(String? contactId) async {
    List<Map<String,Object?>>? list = await _db?.rawQuery("SELECT * FROM user_data where user_id = ? and config_key = ?", [contactId,DBManager.KEY_GROUP_CONTACT]);
    if (list != null && list.length > 0) {
      return _decode(list[0]["config_value"] as String);
    }
    return null;
  }

  static Future<int?> saveGroupAllContact(String key,dynamic contacts,String? userId) async {
    if(userId == null)return 0;
    return await DBManager.saveUserConfig(key, jsonEncode(contacts), userId);
  }

  static Future<dynamic> getGroupAllContact(String? key,String? userId) async {
    List<Map<String,Object?>>? list = await _db?.rawQuery("SELECT * FROM user_data where user_id = ? and config_key = ?", [userId,key]);
    if (list != null && list.length > 0) {
      return _decode(list[0]["config_value"] as String);
    }
    return null;
  }

  static Future<Object?> getUserConfig(String key,String userId) async {
    List<Map<String,Object?>>? list = await _db?.rawQuery("SELECT * FROM user_data where user_id = ? and config_key = ?", [userId,key]);
    if (list != null && list.length > 0) {
      return _decode(list[0]["config_value"] as String);
    }
    return null;
  }

  static Future<List<Object?>?> getConfig(String key) async {
    List<Map<String,Object?>>? list = await _db?.rawQuery("SELECT * FROM user_data where config_key = ?", [key]);
    if (list != null && list.length > 0) {
      List<Object?> tempList  = [];
      list.forEach((element) {
        tempList.add(_decode(element["config_value"] as String));
      });
      return tempList;
    }
    return null;
  }


  static String _encode(String data){
    return EncryptUtils.encrypt(base64.encode(utf8.encode(data)));
    return base64.encode(utf8.encode(data));
  }


  static String _decode(String data){
    try{
      return utf8.decode(base64.decode(EncryptUtils.decrypt(data)));
    }catch(e){
      print(e);
      return utf8.decode(base64.decode(data));
    }
  }

  static Future<bool> removeUserConfig(String key,String userId) async {
    int? count = await _db?.rawDelete('DELETE FROM user_data WHERE config_key = ? and user_id = ?', [key,userId]);
    return count! > 1;
  }

  static Future<Object?> removeAllUserConfig() async {
    int? count = await _db?.rawDelete('DELETE FROM user_data', []);
    return null;
  }



  static Future<int?> saveMessageObject(Message message,{int? read}) async {
    Map<String,Object?> map = new Map();
    String? userId = Global.profile.currentAccount?.getTagAddress();
    String? contactId = Global.profile.currentAccount?.getTagAddress() == message.from ? message.to : message.from;
    message.createTime ??= DateTime.now().millisecondsSinceEpoch;
    map["content"] = jsonEncode(message);
    map["user_id"] = userId;
    map["chat_id"] = message.chatId;
    map["msg_id"] = message.msgId;
    map["read_state"] = read;
    map["create_time"] = message.createTime;

    if (message.id == null) {
      message.id = await _db?.insert("message", map);
      map["content"] = jsonEncode(message);
      await _db?.rawUpdate(
        'UPDATE message SET content = ?, create_time = ? WHERE id = ?',
        [map["content"], message.createTime, message.id],
      );
    } else {
      await _db?.rawUpdate(
        'UPDATE message SET content = ?, create_time = ? WHERE id = ?',
        [map["content"], message.createTime, message.id],
      );
    }

    return message.id;
  }


  static Future<Message?> getMessageByMsgId(String msgId) async {
    return getMessage(Global.profile.currentAccount!.getTagAddress()!, msgId);
  }

  static Future<Message?> getMessage(String userId,String msgId) async {
    List<Map<String,Object?>>? list = await _db?.rawQuery("SELECT * FROM message where user_id = ? and msg_id = ?", [userId,msgId]);
    if (list != null && list.length > 0) {
      Object? object;
      list.forEach((element) {
        object = element["content"];
      });
      if(object == null){
        return null;
      }else{
        return Message.fromJson(jsonDecode(object as String));
      }
    }
    return null;
  }

  static Future<List<Object?>?> getMessages(String userId,int chatId,{int? lastTime,int? lastId,int size = 0}) async {
    List<Map<String, Object?>>? list;

    if (size > 0) {
      if (lastTime != null) {
        // 优先用 create_time 分页（新逻辑）
        list = await _db?.rawQuery(
          "SELECT * FROM message WHERE user_id = ? AND chat_id = ? AND create_time < ? ORDER BY create_time DESC LIMIT ?",
          [userId, chatId, lastTime, size],
        );
      } else if (lastId != null) {
        // 备用：用 id 分页（兼容旧逻辑）
        list = await _db?.rawQuery(
          "SELECT * FROM message WHERE user_id = ? AND chat_id = ? AND id < ? ORDER BY create_time DESC LIMIT ?",
          [userId, chatId, lastId, size],
        );
      } else {
        // 第一页查询（不传锚点）
        list = await _db?.rawQuery(
          "SELECT * FROM message WHERE user_id = ? AND chat_id = ? ORDER BY create_time DESC LIMIT ?",
          [userId, chatId, size],
        );
      }
    } else {
      // 不分页查询
      list = await _db?.rawQuery(
        "SELECT * FROM message WHERE user_id = ? AND chat_id = ? ORDER BY create_time DESC",
        [userId, chatId],
      );
    }

    if (list != null && list.isNotEmpty) {
      return list.map((e) => e["content"]).toList();
    }
    return null;
  }

  static Future<List<Object?>?> getUnreadMessages(String userId,int chatId) async {
    final List<Map<String, Object?>>? list = await _db?.rawQuery(
      "SELECT * FROM message WHERE user_id = ? AND chat_id = ? AND read_state IS NULL ORDER BY create_time DESC",
      [userId, chatId],
    );

    if (list != null && list.isNotEmpty) {
      return list.map((e) => e["content"]).toList();
    }
    return null;
  }


  static Future<List<Object?>?> getUserAllMessages(String userId) async {
    List<Map<String,Object?>>? list = await _db?.rawQuery("SELECT * FROM message where user_id = ?", [userId]);
    if (list != null && list.length > 0) {
      List<Object?> tempList  = [];
      list.forEach((element) {
        tempList.add(element["content"]);
      });
      return tempList;
    }
    return null;
  }

  static Future<Set<String>> getMessageIdsAfterTargetMessage({
    required String userId,
    required int chatId,
    required String targetMsgId,
  }) async {
    // 1. 查询目标消息的create_time
    final targetMessage = await _db?.rawQuery(
      '''
    SELECT create_time FROM message 
    WHERE 
      user_id = ? AND 
      chat_id = ? AND 
      msg_id = ?
    LIMIT 1
    ''',
      [userId, chatId, targetMsgId],
    );

    if (targetMessage == null || targetMessage.isEmpty) {
      return {};
    }

    final targetCreateTime = targetMessage.first['create_time'] as int;

    // 2. 查询更新的消息的msg_id
    final result = await _db?.rawQuery(
      '''
    SELECT msg_id FROM message 
    WHERE 
      user_id = ? AND 
      chat_id = ? AND 
      create_time >= ?
    ORDER BY create_time ASC
    ''',
      [userId, chatId, targetCreateTime],
    );

    final msgIds = result
        ?.map((e) => e['msg_id'] as String)
        .where((id) => id.isNotEmpty)
        .toSet() ?? {};

    return msgIds;
  }


  static Future<bool> removeMessage(int id) async {
    int? count = await _db?.rawDelete('DELETE FROM message WHERE id = ?', [id]);
    return count! > 1;
  }

  static Future<bool> removeMessageByMsgId(String msgId) async {
    int? count = await _db?.rawDelete('DELETE FROM message WHERE msg_id = ?', [msgId]);
    return count! > 1;
  }

  static Future<Object?> removeContactMessages(String userId,int chatId) async {
    int? count = await _db?.rawDelete('DELETE FROM message WHERE user_id = ? and chat_id = ?', [userId,chatId]);
    return null;
  }

  static Future<Object?> removeUserMessages(String userId) async {
    int? count = await _db?.rawDelete('DELETE FROM message WHERE user_id = ?', [userId]);
    return null;
  }

  static Future<Object?> removeAllMessages() async {
    int? count = await _db?.rawDelete('DELETE FROM message', []);
    return null;
  }


  static Future<int?> saveContact(int? id,String userId,String contactId,String content) async {
    Map<String,Object?> map = new Map();
    map["content"] = content;
    map["user_id"] = userId;
    map["contact_id"] = contactId;
    if(id == null){
      id = await _db?.insert("contact", map);
      map["id"] = id;
      Contact contact = Contact.fromJson(jsonDecode(content));
      contact.id = id;
      content = jsonEncode(contact);
      await _db?.rawUpdate(
          'UPDATE contact SET content = ? WHERE id = ?',
          [content, id]);
    }else{
      await _db?.rawUpdate(
          'UPDATE contact SET content = ? WHERE id = ?',
          [content, id]);
    }
    return id;
  }

  static Future<int?> saveContactObj(Contact contact) async {
    Map<String,Object?> map = new Map();
    map["content"] = jsonEncode(contact);
    map["user_id"] = Global.profile.currentAccount?.getTagAddress();
    map["contact_id"] = contact.address;
    int? count = await _db?.rawUpdate('UPDATE contact SET content = ? WHERE user_id = ? and contact_id = ?', [jsonEncode(contact), map["user_id"],map["contact_id"]]);
    if(count == 0){
      contact.id = await _db?.insert("contact", map);
      map["content"] = jsonEncode(contact);
      await _db?.rawUpdate(
          'UPDATE contact SET content = ? WHERE id = ?',
          [jsonEncode(contact), contact.id]);
    }
    return contact.id;
  }


  static Future<Contact?> getContact(String userId,String contactId) async {
    List<Map<String,Object?>>? list = await _db?.rawQuery("SELECT * FROM contact where user_id = ? and contact_id = ?", [userId,contactId]);
    if (list != null && list.length > 0) {
      Object? object;
      list.forEach((element) {
        object = element["content"];
      });
      if(object == null){
        return null;
      }else{
        return Contact.fromJson(jsonDecode(object as String));
      }
    }
    return null;
  }

  static Future<int?> saveSession(int? id,String userId,String chatId,String content) async {
    print("saveSessionObject1");
    print(content);
    Map<String,Object?> map = new Map();
    map["content"] = content;
    map["user_id"] = userId;
    map["chat_id"] = chatId;
    if(id == null){
      id = await _db?.insert("session", map);
      map["id"] = id;
      Session session = Session.fromJson(jsonDecode(content));
      session.id = id;
      content = jsonEncode(session);
      await _db?.rawUpdate(
          'UPDATE session SET content = ? WHERE id = ?',
          [content, id]);
    }else{
      await _db?.rawUpdate(
          'UPDATE session SET content = ? WHERE id = ?',
          [content, id]);
    }
    return id;
  }

  static Future<int?> saveSessionObject(Session session) async {
    print("saveSessionObject2");
    print(jsonEncode(session));
    if(session.chatId == null) return -1;
    Map<String,Object?> map = new Map();
    map["content"] = jsonEncode(session);
    map["user_id"] = Global.profile.currentAccount?.getTagAddress();
    map["chat_id"] = session.chatId;
    int? count = await _db?.rawUpdate('UPDATE session SET content = ? WHERE user_id = ? and chat_id = ?', [jsonEncode(session), map["user_id"],session.chatId]);
    if(count == 0){
      session.id = await _db?.insert("session", map);
      map["content"] = jsonEncode(session);
      await _db?.rawUpdate(
          'UPDATE session SET content = ? WHERE id = ?',
          [jsonEncode(session), session.id]);
    }
    return session.id;
  }

  static Future<Session?> getSessionByCurrentUser(int chatId) async {
    return getSession(Global.profile.currentAccount!.address!, chatId);
  }

  static Future<Session?> getSession(String userId,int chatId) async {
    List<Map<String,Object?>>? list = await _db?.rawQuery("SELECT * FROM session where user_id = ? and chat_id = ?", [userId,chatId]);
    if (list != null && list.length > 0) {
      Object? object;
      list.forEach((element) {
        object = element["content"];
      });
      if(object == null){
        return null;
      }else{
        return Session.fromJson(jsonDecode(object as String));
      }
    }
    return null;
  }

  static Future<List<Object?>?> getSessions(String? userId) async {
    List<Map<String,Object?>>? list = await _db?.rawQuery("SELECT * FROM session where user_id = ?", [userId]);
    if (list != null && list.length > 0) {
      List<Object?> tempList  = [];
      list.forEach((element) {
        tempList.add(element["content"]);
      });
      return tempList;
    }
    return null;
  }


  static Future<List<Object?>?> getAllSessions() async {
    List<Map<String,Object?>>? list = await _db?.rawQuery("SELECT * FROM session");
    if (list != null && list.length > 0) {
      List<Object?> tempList  = [];
      list.forEach((element) {
        tempList.add(element["content"]);
      });
      return tempList;
    }
    return null;
  }


  static Future<bool> removeSession(int id) async {
    int? count = await _db?.rawDelete('DELETE FROM session WHERE id = ?', [id]);
    return count! > 1;
  }


  static Future<Object?> removeChatIdSession(String userId,int chatId) async {
    int? count = await _db?.rawDelete('DELETE FROM session WHERE user_id = ? and chat_id = ?', [userId,chatId]);
    return null;
  }

  static Future<Object?> removeUserAllSession(String userId,) async {
    int? count = await _db?.rawDelete('DELETE FROM session WHERE user_id = ?', [userId]);
    return null;
  }

  static Future<Object?> removeAllSession() async {
    int? count = await _db?.rawDelete('DELETE FROM session', []);
    return null;
  }




}