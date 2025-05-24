import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:sprintf/sprintf.dart';

import '../common/func.dart';
import '../i10n/localization_intl.dart';
import 'message.dart';

SessionList _$ListFromJson(Map<String, dynamic> json) {
  return SessionList((json['list'] as List)
      .map((e) => e == null ? null : Session.fromJson(e as Map<String, dynamic>))
      .toList());
}

Map<String, dynamic> _$ListToJson(SessionList instance) =>
    <String, dynamic>{'list': instance.list};

@JsonSerializable()
class SessionList extends Object {
  @JsonKey(name: 'list')
  List<Session?>? list;

  SessionList(this.list,);

  factory SessionList.fromJson(Map<String, dynamic> srcJson) => _$ListFromJson(srcJson);

  Map<String, dynamic> toJson() => _$ListToJson(this);
}

Session _$FromJson(Map<String, dynamic> json) {
  return Session()
    ..id = json["id"] as int?
    ..unreadCount = json["unreadCount"] as int?
    ..type = json["type"] as int?
    ..autoClearDays = json["autoClearDays"] == null ? 0 : json["autoClearDays"] as int?
    ..level = json["level"] == null ? 0 : json["level"] as int?
    ..chatId = json["chatId"] as int?
    ..memberNumber = json["memberNumber"] as int?
    ..color = json["color"] as int?
    ..online = json["online"] as int?
    ..lastLoginTime = json["lastLoginTime"] as int?
    ..des = json["des"] as String?
    ..backImg = json["backImg"] as String?
    ..avatar = json["avatar"] as String?
    ..contact = json["contact"] as String?
    ..owner = json["owner"] as String?
    ..name = json["name"] as String?
    ..sex = json["sex"] as String?
    ..reminder = json["reminder"] == null ? false : json["reminder"] as bool?
    ..lastMessage = json["lastMessage"] as String?
    ..messageNickname = json["messageNickname"] as String?
    ..groupMaster = json["groupMaster"] as String?
    ..nickname = json["nickname"] as String?
    ..notice = json["notice"] as dynamic
    ..groupAdmins = json["groupAdmins"] as dynamic
    ..groupVerify = json["groupVerify"] as int?
    ..mute = json["mute"] as bool?
    ..disableAddFriend = json["disableAddFriend"] as bool?
    ..join = json["join"] == null ? true : json["join"] as bool?
    ..otherAutoClearDays = json["otherAutoClearDays"] as int?
    ..time = json["time"] as int?
    ..lastHistoryId = json["lastHistoryId"] as String?;;
}

Map<String, dynamic> _$ToJson(Session instance) => <String, dynamic>{
  'id': instance.id,
  'chatId': instance.chatId,
  'owner': instance.owner,
  'contact': instance.contact,
  'name': instance.name,
  'avatar': instance.avatar,
  'lastMessage': instance.lastMessage,
  'messageNickname': instance.messageNickname,
  'unreadCount': instance.unreadCount,
  'time': instance.time,
  'type': instance.type,
  'autoClearDays': instance.autoClearDays,
  'memberNumber': instance.memberNumber,
  'level': instance.level,
  'sex': instance.sex,
  'color': instance.color,
  'des': instance.des,
  'backImg': instance.backImg,
  'groupMaster': instance.groupMaster,
  'reminder': instance.reminder,
  'nickname': instance.nickname,
  'online': instance.online,
  'lastLoginTime': instance.lastLoginTime,
  'notice': instance.notice,
  'groupAdmins': instance.groupAdmins,
  'groupVerify': instance.groupVerify,
  'mute': instance.mute,
  'disableAddFriend': instance.disableAddFriend,
  'otherAutoClearDays': instance.otherAutoClearDays,
  'join': instance.join,
  'lastHistoryId': instance.lastHistoryId,
};

@JsonSerializable()
class Session extends Object {
  Session();

  int? id;
  int? chatId;
  String? owner;
  String? contact;
  String? groupMaster;
  dynamic groupAdmins;
  int? groupVerify;
  String? name;
  String? nickname;
  String? des;
  String? backImg;
  String? avatar;
  // Uint8List? avatarBytes;
  String? sex;
  String? lastMessage;
  String? messageNickname;
  int? type;//1群聊，2私聊 20公告 21群申请
  int? unreadCount;
  bool? reminder = true;
  bool? disableAddFriend = false;
  bool? mute = false; //禁言
  int? time;
  int? memberNumber;
  int? autoClearDays = 0;
  int? otherAutoClearDays = 0;
  int? level = 0;
  int? color;
  int? online;
  int? lastLoginTime;
  dynamic notice;
  bool? join = true;
  String? lastHistoryId;

  int event = 1; //1添加 2更新 3删除


  GlobalKey key = GlobalKey();

  factory Session.fromJson(Map<String,dynamic> json) => _$FromJson(json);
  Map<String, dynamic> toJson() => _$ToJson(this);


  void setLastMessage(Message message,BuildContext? context){
    createColor();
    // if(TextUtils.isEmpty(message.content))return;
    setMessageType(message);
  }


  Future<void> updateLastMessage() async{
    var ms = await DBManager.getMessages(Global.profile.currentAccount!.address!,chatId!,size: 1);
    if(ms!= null && ms.length >0){
      Message message = Message.fromJson(jsonDecode(ms[0] as String));
      setMessageType(message);
    }else{
      lastMessage = "";
      messageNickname = "";
      unreadCount = 0;
    }
  }

  Future<void> setUnreadMessage(dynamic element,BuildContext? context) async {
    createColor();
    type = element["chatType"];
    time = DateTime.parse(element["lastSendTime"]).millisecondsSinceEpoch;
    owner = Global.profile.currentAccount?.address;
    chatId = element["chatId"];
    if(type == 2){
      contact = element["address"];
      if(TextUtils.isEmpty(element["avatar"])){
        // avatar = await WebSocketManager.createAvatar(contact);
        // avatarBytes = base64Decode(avatar!);
      }else{
        avatar = element["avatar"];
      }
    }else{
      if(!TextUtils.isEmpty(element["avatar"])){
        avatar = element["avatar"];
      }
    }

    if(!TextUtils.isEmpty(element["name"])){
      name = element["name"];
    }
    Message message = Message();
    message.msgType = element["msgType"];
    message.content = element["lastMsgResume"] ?? '';
    setMessageType(message);
    messageNickname = element["userRemark"] ?? element["lastFromNick"];
    unreadCount = (unreadCount ?? 0) + int.parse(element["notReadCount"].toString());
  }

  void setMessageType(Message? message){
    lastMessage = getMessageText(message);
  }

  void createColor(){
    if(color == null){
      Color c = Color.fromARGB(
        255,
        Random.secure().nextInt(200),
        Random.secure().nextInt(200),
        Random.secure().nextInt(200),
      );
      color = c.value;
    }
  }

  String? getName(BuildContext context){
    if(type == 1){
      return (name ?? "") + "(${memberNumber})";
      if(Global.profile.locale?.contains("zh") == true){
        return (name ?? "") + "(${memberNumber})";
      }else{
        return "Official group" + "(${memberNumber})";
      }
    }else{
      return !TextUtils.isEmpty(nickname) ? nickname : name;
    }
  }

  String? getNickname(){
    return !TextUtils.isEmpty(nickname) ? nickname : name;
  }


  String? getLastLoginTime(BuildContext context){
    if(lastLoginTime == null){
      return LanguageLocalizations.of(context).recent_login;
    }else{
      var today = timestampToYMD(DateTime.now().millisecondsSinceEpoch);
      var date = timestampToYMD(lastLoginTime!);
      if(today == date){
        var hour = DateTime.now().hour - DateTime.fromMillisecondsSinceEpoch(lastLoginTime!).hour;
        var minute = DateTime.now().minute - DateTime.fromMillisecondsSinceEpoch(lastLoginTime!).minute;
        if(hour == 0){
          return sprintf(LanguageLocalizations.of(context).last_login_in_minute,["$minute"]);
        }else{
          return sprintf(LanguageLocalizations.of(context).last_login_in_hour,["$hour"]);
        }
      }
      return LanguageLocalizations.of(context).recent_login;
      var dateTime = DateTime.now();
      var lastLogin = DateTime.fromMillisecondsSinceEpoch(lastLoginTime!);
      dateTime = dateTime.subtract(Duration(days: 1));
      var yesterday = timestampToYMD(dateTime.millisecondsSinceEpoch);
      if(yesterday == date){
        return sprintf(LanguageLocalizations.of(context).last_login_in_day,["1"]);
      }
      return sprintf(LanguageLocalizations.of(context).last_login_in_day,[(dateTime.difference(lastLogin)).inDays.toString()]);
    }
  }

  bool isManager(){
    return groupMaster == Global.profile.currentAccount?.address || (groupAdmins?.toString().contains(Global.profile.currentAccount!.address!) == true);
  }


  bool isOffline(){
    return online == 0 || online == null;
  }

  String getLastMessage(){
    var lastMessage = "";
    lastMessage = this.lastMessage ?? "";
    if(TextUtils.isEmpty(lastMessage)){
      return getClearMessage();
    }
    return lastMessage;
  }

  String getClearMessage(){
    if(autoClearDays == null && otherAutoClearDays == null)return "";
    var people = "";
    var days = 0;
    if(autoClearDays != null && autoClearDays! > 0){
      people = LanguageLocalizations.of(getCurrentContext()).you;
      days = autoClearDays!;
    }
    if(otherAutoClearDays != null && otherAutoClearDays! > 0){
      if(type == 1){
        people = LanguageLocalizations.of(getCurrentContext()).group_manager;
      }else{
        people = getNickname() ?? "";
      }
      days = otherAutoClearDays!;
    }

    if(autoClearDays != null && otherAutoClearDays !=null){
      if(autoClearDays != 0 && otherAutoClearDays != 0){
        if(otherAutoClearDays! >= autoClearDays!){
          people = LanguageLocalizations.of(getCurrentContext()).you;
          days = autoClearDays!;
        }
      }
    }
    if(days != 0){
      return sprintf(LanguageLocalizations.of(getCurrentContext()).setup_auto_clear,[people,days.toString()]);
    }
    return "";
  }

  int getAutoClearDays(){
    if(autoClearDays != null && otherAutoClearDays !=null){
      if(autoClearDays != 0 && otherAutoClearDays != 0){
        return min(autoClearDays!, otherAutoClearDays!);
      }
    }
    if(autoClearDays != null && autoClearDays != 0){
      return autoClearDays!;
    }
    if(otherAutoClearDays != null && otherAutoClearDays != 0){
      return otherAutoClearDays!;
    }
    return 0;
  }


  Future<void> autoClearMessage() async {
    var acd = otherAutoClearDays;
    if(acd == null || acd == 0 || (acd > (this.autoClearDays ?? 9999))){
      acd = autoClearDays;
    }
    if(acd != 0){
      var list = await DBManager.getMessages(Global.profile.currentAccount!.address!,this.chatId!,size: -1);
      var time = acd! * 60000 * 60 * 24;
      var timestamp = DateTime.now().millisecondsSinceEpoch;
      list?.forEach((element) {
        if(element is String){
          Message message = Message.fromJson(jsonDecode(element));
          if(timestamp - message.createTime! > time){
            DBManager.removeMessage(message.id!);
          }
        }
      });
    }

  }

}