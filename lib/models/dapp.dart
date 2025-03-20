import 'package:json_annotation/json_annotation.dart';

DAppList _$ListFromJson(Map<String, dynamic> json) {
  return DAppList((json['list'] as List)
      .map((e) => e == null ? null : DApp.fromJson(e as Map<String, dynamic>))
      .toList());
}

DAppList _$ListFromJsonList(List<dynamic> json) {
  return DAppList((json)
      .map((e) => e == null ? null : DApp.fromJson(e as Map<String, dynamic>))
      .toList());
}

Map<String, dynamic> _$ListToJson(DAppList instance) =>
    <String, dynamic>{'list': instance.list};

@JsonSerializable()
class DAppList extends Object {
  @JsonKey(name: 'list')
  List<DApp?>? list;

  DAppList(this.list,);

  factory DAppList.fromJson(Map<String, dynamic> srcJson) => _$ListFromJson(srcJson);

  factory DAppList.fromJsonList(List<dynamic> srcJson) => _$ListFromJsonList(srcJson);
  Map<String, dynamic> toJson() => _$ListToJson(this);
}

DApp _$FromJson(Map<String, dynamic> json) {
  return DApp()
    ..id = json["id"] as int?
    ..name = json["name"] as String?
    ..remark = json["remark"] as String?
    ..url = json["url"] as String?
    ..image = json["image"] as String?
    ..chainImages = json["chainImages"] as dynamic
    ..groupsCount = json["groupsCount"] as int?
    ..chainNames = json["chainNames"] as String?
    ..groupIds = json["groupIds"] as String?
    ..typeId = json["typeId"] as int?
    ..visitedTime = json["visitedTime"] as int?
    ..chainNums = json["chainNums"] as String?;
}

Map<String, dynamic> _$ToJson(DApp instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'remark': instance.remark,
  'url': instance.url,
  'image': instance.image,
  'typeId': instance.typeId,
  'chainNums': instance.chainNums,
  'chainImages': instance.chainImages,
  'groupsCount': instance.groupsCount,
  'chainNames': instance.chainNames,
  'groupIds': instance.groupIds,
  'visitedTime': instance.visitedTime,
};

@JsonSerializable()
class DApp extends Object {
  DApp();

  int? id;
  String? name;
  String? remark;
  String? url;
  String? image;
  int? typeId;
  String? chainNums;
  dynamic chainImages;
  int? groupsCount;
  String? chainNames;
  String? groupIds;
  int? visitedTime;

  factory DApp.fromJson(Map<String,dynamic> json) => _$FromJson(json);
  Map<String, dynamic> toJson() => _$ToJson(this);
}