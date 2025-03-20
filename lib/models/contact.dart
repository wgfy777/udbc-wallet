import 'package:FlutterProject/common/global.dart';
import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

ContactList _$ListFromJson(Map<String, dynamic> json) {
  return ContactList((json['list'] as List)
      .map((e) => e == null ? null : Contact.fromJson(e as Map<String, dynamic>))
      .toList());
}

Map<String, dynamic> _$ListToJson(ContactList instance) =>
    <String, dynamic>{'list': instance.list};

@JsonSerializable()
class ContactList extends Object {
  @JsonKey(name: 'list')
  List<Contact?>? list;

  ContactList(this.list,);

  factory ContactList.fromJson(Map<String, dynamic> srcJson) => _$ListFromJson(srcJson);

  Map<String, dynamic> toJson() => _$ListToJson(this);
}

Contact _$FromJson(Map<String, dynamic> json) {
  return Contact()
    ..id = json["id"] as int?
    ..address = json["address"] as String?
    ..avatar = json["avatar"] as String?
    ..nickname = json["nickname"] as String?
    ..chatId = json["chatId"] as int?
    ..time = json["time"] as int?;
}

Map<String, dynamic> _$ToJson(Contact instance) => <String, dynamic>{
  'id': instance.id,
  'address': instance.address,
  'avatar': instance.avatar,
  'chatId': instance.chatId,
  'nickname': instance.nickname,
  'time': instance.time
};

@JsonSerializable()
class Contact extends Object {
  Contact();

  int? id;
  String? address;
  String? avatar;
  String? nickname;
  // Uint8List? avatarBytes;
  int? chatId;
  int? time;

  factory Contact.fromJson(Map<String,dynamic> json) => _$FromJson(json);
  Map<String, dynamic> toJson() => _$ToJson(this);

  bool isSelf(){
    return address == Global.profile.currentAccount?.address;
  }

}