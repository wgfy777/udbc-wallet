import 'package:FlutterProject/models/coin.dart';
import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

TransferRecordList _$ListFromJson(Map<String, dynamic> json) {
  return TransferRecordList((json['list'] as List)
      .map((e) => e == null ? null : TransferRecord.fromJson(e as Map<String, dynamic>))
      .toList());
}
TransferRecordList _$ListFromJsonList(List<dynamic> json) {
  return TransferRecordList((json)
      .map((e) => e == null ? null : TransferRecord.fromJson(e as Map<String, dynamic>))
      .toList());
}

Map<String, dynamic> _$ListToJson(TransferRecordList instance) =>
    <String, dynamic>{'list': instance.list};

@JsonSerializable()
class TransferRecordList extends Object {
  @JsonKey(name: 'list')
  List<TransferRecord?>? list;

  TransferRecordList(this.list,);

  factory TransferRecordList.fromJson(Map<String, dynamic> srcJson) => _$ListFromJson(srcJson);

  factory TransferRecordList.fromJsonList(List<dynamic> srcJson) => _$ListFromJsonList(srcJson);

  Map<String, dynamic> toJson() => _$ListToJson(this);
}

TransferRecord _$FromJson(Map<String, dynamic> json) {
  return TransferRecord()
    ..id = json["id"] as int?
    ..coin = json["coin"] as String?
    ..amount = json["amount"] as num?
    ..fromAddress = json["fromAddress"] as String?
    ..toAddress = json["toAddress"] as String?
    ..time = json["time"] as String?
    ..hash = json["hash"] as String?
    ..blockNum = json["blockNum"] as int?
    ..blockHash = json["blockHash"] as String?
    ..status = json["status"] as int?
    ..type = json["type"] as String?
    ..img = json["img"] as String?
    ..chainImg = json["chainImg"] as String?
    ..chainName = json["chainName"] as String?
    ..explorerUrl = json["explorerUrl"] as String?
    ..chainNum = json["chainNum"] as int?;
}

Map<String, dynamic> _$ToJson(TransferRecord instance) => <String, dynamic>{
  'id': instance.id,
  'coin': instance.coin,
  'amount': instance.amount,
  'fromAddress': instance.fromAddress,
  'toAddress': instance.toAddress,
  'time': instance.time,
  'hash': instance.hash,
  'chainNum': instance.chainNum,
  'blockNum': instance.blockNum,
  'blockHash': instance.blockHash,
  'status': instance.status,
  'type': instance.type,
  'img': instance.img,
  'chainImg': instance.chainImg,
  'chainName': instance.chainName,
  'explorerUrl': instance.explorerUrl,
};

@JsonSerializable()
class TransferRecord extends Object {

  TransferRecord();

  int? id;
  String? coin;
  num? amount;
  String? fromAddress;
  String? toAddress;
  String? time;
  String? hash;
  int? chainNum;
  int? blockNum;
  String? blockHash;
  int? status;
  String? type;
  String? img;
  String? chainImg;
  String? chainName;
  String? explorerUrl;
  Coin? coinObj;

  factory TransferRecord.fromJson(Map<String,dynamic> json) => _$FromJson(json);
  Map<String, dynamic> toJson() => _$ToJson(this);
}