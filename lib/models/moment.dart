import 'dart:typed_data';

import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/models/session.dart';
import 'package:flutter/cupertino.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:wechat_assets_picker/wechat_assets_picker.dart';

import '../common/func.dart';

MomentList _$ListFromJson(Map<String, dynamic> json) {
  return MomentList((json['list'] as List)
      .map((e) => e == null ? null : Moment.fromJson(e as Map<String, dynamic>))
      .toList());
}

Map<String, dynamic> _$ListToJson(MomentList instance) =>
    <String, dynamic>{'list': instance.list};

@JsonSerializable()
class MomentList extends Object {
  @JsonKey(name: 'list')
  List<Moment?>? list;

  MomentList(this.list,);

  factory MomentList.fromJson(Map<String, dynamic> srcJson) => _$ListFromJson(srcJson);

  Map<String, dynamic> toJson() => _$ListToJson(this);
}

Moment _$FromJson(Map<String, dynamic> json) {
  return Moment()
    ..id = json["id"] as int?
    ..address = json["address"] as String?
    ..content = json["content"] as String?
    ..avatar = json["avatar"] as String?
    ..imgs = json["imgs"] as String?
    ..createTime = json["createTime"] as String?
    ..nickName = json["nickName"] as String?
    ..areType = json["areType"] as int?
    ..verify = json["verify"] as int?
    ..imageList = json["imageList"] as List<dynamic>?
    ..likeList = json["likeList"] as List<dynamic>?
    ..commentList = json["commentList"] as List<dynamic>?
    ..members = json["members"] as List<dynamic>?;
}

Map<String, dynamic> _$ToJson(Moment instance) => <String, dynamic>{
  'id': instance.id,
  'address': instance.address,
  'content': instance.content,
  'imgs': instance.imgs,
  'areType': instance.areType,
  'verify': instance.verify,
  'imageList': instance.imageList,
  'avatar': instance.avatar,
  'nickName': instance.nickName,
  'createTime': instance.createTime,
  'members': instance.members,
  'likeList': instance.likeList,
  'commentList': instance.commentList,
};

@JsonSerializable()
class Moment extends Object {
  Moment();

  int? id;
  String? address;
  String? content;
  String? avatar;
  String? createTime;
  String? imgs;
  String? nickName;
  int? areType;
  int? verify;
  List<dynamic>? imageList;
  List<dynamic>? members;
  List<dynamic>? likeList;
  List<dynamic>? commentList;
  List<AssetEntity>? photoFiles;
  List<Session?>? contacts;



  GlobalKey key = GlobalKey();

  factory Moment.fromJson(Map<String,dynamic> json) => _$FromJson(json);
  Map<String, dynamic> toJson() => _$ToJson(this);


  bool isSelfSend(){
    return address == Global.profile.currentAccount?.address;
  }

  bool isToday(){
    return timestampToYMD(DateTime.parse(createTime!).millisecondsSinceEpoch) == timestampToYMD(DateTime.now().millisecondsSinceEpoch);
  }




}