import 'package:FlutterProject/common/global.dart';
import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

NetworkList _$ListFromJson(Map<String, dynamic> json) {
  return NetworkList((json['list'] as List)
      .map((e) => e == null ? null : Network.fromJson(e as Map<String, dynamic>))
      .toList());
}
NetworkList _$ListFromJsonList(List<dynamic> json) {
  return NetworkList((json)
      .map((e) => e == null ? null : Network.fromJson(e as Map<String, dynamic>))
      .toList());
}

Map<String, dynamic> _$ListToJson(NetworkList instance) =>
    <String, dynamic>{'list': instance.list};

@JsonSerializable()
class NetworkList extends Object {
  @JsonKey(name: 'list')
  List<Network?>? list;

  NetworkList(this.list,);

  factory NetworkList.fromJson(Map<String, dynamic> srcJson) => _$ListFromJson(srcJson);

  factory NetworkList.fromJsonList(List<dynamic> srcJson) => _$ListFromJsonList(srcJson);

  Map<String, dynamic> toJson() => _$ListToJson(this);
}

Network _$FromJson(Map<String, dynamic> json) {
  return Network()
    ..name = json["name"] as String?
    ..rpcUrl = json["rpcUrl"] as String?
    ..scanUrl = json["scanUrl"] as String?
    ..chainNum = json["chainNum"] as int?
    ..id = json["id"] as int?
    ..explorerUrl = json["explorerUrl"] as String?
    ..img = json["img"] as String?
    ..speed = json["speed"] as String?
    ..usable = json["usable"] as bool?
    ..color = json["color"] as int?
    ..networkColor = json["networkColor"] as int?
    ..currentNode = json["currentNode"] as dynamic
    ..addressBook = json["addressBook"] as dynamic
    ..symbol = json["symbol"] as String?;
}

Map<String, dynamic> _$ToJson(Network instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'rpcUrl': instance.rpcUrl,
  'scanUrl': instance.scanUrl,
  'chainNum': instance.chainNum,
  'symbol': instance.symbol,
  'explorerUrl': instance.explorerUrl,
  'img': instance.img,
  'usable': instance.usable,
  'speed': instance.speed,
  'color': instance.color,
  'networkColor': instance.networkColor,
  'currentNode': instance.currentNode,
  'addressBook': instance.addressBook,
};

@JsonSerializable()
class Network extends Object {
  Network({this.name,this.rpcUrl,this.chainNum,this.symbol,this.explorerUrl,this.scanUrl,this.img});

  int? id;
  String? name;
  String? rpcUrl;
  String? scanUrl;
  int? chainNum;
  String? symbol;
  String? explorerUrl;
  String? img;
  bool? usable;
  String? speed;
  int? color;
  int? networkColor;
  dynamic currentNode;
  dynamic addressBook;

  factory Network.fromJson(Map<String,dynamic> json) => _$FromJson(json);
  Map<String, dynamic> toJson() => _$ToJson(this);

  bool isSupportChat(){
    return !isTron() && !isBitcoin();
  }

  bool isSupportDApp(){
    return !isTron() && !isBitcoin();
  }

  bool isTron(){
    return rpcUrl?.contains("trongrid.io") == true;
  }

  bool isBitcoin(){
    return rpcUrl?.contains("go.getblock.io") == true;
  }

  void addAddress(dynamic address){
    if(addressBook == null){
      addressBook = [];
    }
    (addressBook as List).add(address);
    Global.saveProfile();
  }

  void removeAddress(String? address){
    var item;
    (addressBook as List?)?.forEach((element) {
      if(element["address"] == address){
        item = element;
      }
    });
    if(item != null){
      (addressBook as List?)?.remove(item);
    }
    Global.saveProfile();
  }

}