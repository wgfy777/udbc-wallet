import 'dart:typed_data';

import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/models/session.dart';
import 'package:flutter/cupertino.dart';
import 'package:json_annotation/json_annotation.dart';

MessageList _$ListFromJson(Map<String, dynamic> json) {
  return MessageList((json['list'] as List)
      .map((e) => e == null ? null : Message.fromJson(e as Map<String, dynamic>))
      .toList());
}

Map<String, dynamic> _$ListToJson(MessageList instance) =>
    <String, dynamic>{'list': instance.list};

@JsonSerializable()
class MessageList extends Object {
  @JsonKey(name: 'list')
  List<Message?>? list;

  MessageList(this.list,);

  factory MessageList.fromJson(Map<String, dynamic> srcJson) => _$ListFromJson(srcJson);

  Map<String, dynamic> toJson() => _$ListToJson(this);
}

Message _$FromJson(Map<String, dynamic> json) {
  return Message()
    ..id = json["id"] as int?
    ..msgType = json["msgType"] as int?
    ..chatType = json["chatType"] as int?
    ..duration = json["duration"] as int?
    ..status = json["status"] as int?
    ..cmd = json["cmd"] as int?
    ..groupId = json["groupId"] as String?
    ..chatId = json["chatId"] as int?
    ..length = json["length"] as int?
    ..extras = json["extras"] as dynamic
    ..title = json["title"] as String?
    ..fromName = json["fromName"] as String?
    ..content = json["content"] as String?
    ..avatar = json["avatar"] as String?
    ..to = json["to"] as String?
    ..from = json["from"] as String?
    ..path = json["path"] as String?
    ..url = json["url"] as String?
    ..thumbnail = json["thumbnail"] as String?
    ..thumbnailPath = json["thumbnailPath"] as String?
    ..fileName = json["fileName"] as String?
    ..msgId = json["msgId"] as String?
    ..height = json["height"] as double?
    ..width = json["width"] as double?
    ..revoke = json["revoke"] as bool?
    ..envelopeOpened = json["envelopeOpened"] as bool?
    ..createTime = json["createTime"] as int?;
}

Map<String, dynamic> _$ToJson(Message instance) => <String, dynamic>{
  'id': instance.id,
  'chatId': instance.chatId,
  'title': instance.title,
  'content': instance.content,
  'createTime': instance.createTime,
  'avatar': instance.avatar,
  'to': instance.to,
  'from': instance.from,
  'url': instance.url,
  'path': instance.path,
  'duration': instance.duration,
  'msgType': instance.msgType,
  'chatType': instance.chatType,
  'extras': instance.extras,
  'status': instance.status,
  'width': instance.width,
  'height': instance.height,
  'thumbnail': instance.thumbnail,
  'thumbnailPath': instance.thumbnailPath,
  'fileName': instance.fileName,
  'fromName': instance.fromName,
  'msgId': instance.msgId,
  'groupId': instance.groupId,
  'revoke': instance.revoke,
  'length': instance.length,
  'envelopeOpened': instance.envelopeOpened,
};

@JsonSerializable()
class Message extends Object {
  Message();

  int? id;
  int? chatId;
  String? msgId;
  String? from;
  String? fromName;
  String? to;
  int? cmd;
  int? createTime;
  String? title;
  String? content;
  String? avatar;
  // Uint8List? avatarBytes;
  String? url;
  String? path;
  String? thumbnail;
  String? thumbnailPath;
  int? duration = 0;
  int? msgType;
  int? chatType = 2;
  String? groupId;
  String? fileName;
  String? tronAddress;
  bool? revoke;//撤回
  dynamic extras = {};
  int? status = 0; //撤回 2发送失败 3发送成功 4已读
  int? length = 0;
  bool? envelopeOpened = false;

  GlobalKey key = GlobalKey();
  Widget? itemWidget;
  double? width = 200;
  double? height = 200;
  double? progress = 0;
  String? qrcode;
  bool shotTime = false;
  bool playing = false;
  Message? quoteMessage;
  bool inListChecked = false;

  int event = 1;

  factory Message.fromJson(Map<String,dynamic> json) => _$FromJson(json);
  Map<String, dynamic> toJson() => _$ToJson(this);


  bool isSelfSend(){
    return from == Global.profile.currentAccount?.address;
  }




}