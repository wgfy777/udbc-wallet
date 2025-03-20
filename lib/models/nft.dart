import 'dart:convert';
import 'dart:math';

import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/models/network.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

import 'account.dart';

NftMap _$MapFromJson(Map<String, dynamic> json) {
  print(jsonEncode(json));
  Map<String,List<Nft?>?> map = {};
  json.forEach((key, value) {
    List<Nft?>? list = [];
    if(value is List){
      value.forEach((element) {
        Nft coin = Nft.fromJson(element as Map<String, dynamic>);
        list.add(coin);
      });
    }
    map[key] = list;
  });
  return NftMap(map);
}

NftList _$ListFromJson(Map<String, dynamic> json) {
  return NftList((json['list'] as List)
      .map((e) => e == null ? null : Nft.fromJson(e as Map<String, dynamic>))
      .toList());
}

NftList _$ListFromJsonList(List<dynamic> json) {
  return NftList((json)
      .map((e) => e == null ? null : Nft.fromJson(e as Map<String, dynamic>))
      .toList());
}

Map<String, dynamic> _$ListToJson(NftList instance) =>
    <String, dynamic>{'list': instance.list};

Map<String, dynamic> _$MapToJson(NftMap instance) =>
    <String, dynamic>{'map': instance.map};

@JsonSerializable()
class NftMap extends Object {
  @JsonKey(name: 'map')
  Map<String,List<Nft?>?> map;

  NftMap(this.map,);

  factory NftMap.fromJson(Map<String, dynamic> srcJson) => _$MapFromJson(srcJson);

  Map<String, dynamic> toJson() => _$MapToJson(this);
}

@JsonSerializable()
class NftList extends Object {
  @JsonKey(name: 'list')
  List<Nft?>? list;

  NftList(this.list,);

  factory NftList.fromJson(Map<String, dynamic> srcJson) => _$ListFromJson(srcJson);

  factory NftList.fromJsonList(List<dynamic> srcJson) => _$ListFromJsonList(srcJson);

  Map<String, dynamic> toJson() => _$ListToJson(this);
}

Nft _$FromJson(Map<String, dynamic> json) {
  return Nft()
    ..img = json["img"] as String?
    ..coin = json["coin"] as String?
    ..balance = json["balance"] as String?
    ..contractAddress = json["contractAddress"] as String?
    ..coinProtocol = json["coinProtocol"] as String?
    ..chainNum = json["chainNum"] as int?
    ..cnyPrice = json["cnyPrice"] as int?
    ..sort = json["sort"] as int?
    ..decimalNum = json["decimalNum"] as int?
    ..type = json["type"] as int?
    ..usdtPrice = json["usdtPrice"] as double?
    ..usable = json["usable"] as bool?
    ..color = json["color"] as int?
    ..networkColor = json["networkColor"] as int?;
}

Map<String, dynamic> _$ToJson(Nft instance) => <String, dynamic>{
  'img': instance.img,
  'coin': instance.coin,
  'balance': instance.balance,
  'contractAddress': instance.contractAddress,
  'coinProtocol': instance.coinProtocol,
  'explorerUrl': instance.explorerUrl,
  'chainNum': instance.chainNum,
  'cnyPrice': instance.cnyPrice,
  'sort': instance.sort,
  'type': instance.type,
  'decimalNum': instance.decimalNum,
  'usdtPrice': instance.usdtPrice,
  'usable': instance.usable,
  'color': instance.color,
  'networkColor': instance.networkColor,
};

@JsonSerializable()
class Nft extends Object {
  Nft();

  String? img;
  String? coin;
  String? balance;
  String? contractAddress;
  String? coinProtocol;
  String? explorerUrl;
  int? chainNum;
  int? sort;
  int? decimalNum;
  int? cnyPrice;
  int? type;
  double? usdtPrice;
  bool? usable;
  int? color;
  int? networkColor;

  String getUSDTTotal(){
    // print("balance $balance");
    // print("usdtPrice $usdtPrice");
    return (double.parse(balance ?? "0.0") * (usdtPrice ?? 0.0)).toStringAsFixed(2);
  }

  double getUsdtPrice(){
    return usdtPrice ?? 0;
  }

  Future<String> getBalance(Network? network,Account? account) async {
    String b = await Web3Wallet.getTokenBalance(network, account,contractAddress);
    num result = pow(10, decimalNum!);
    var value = Decimal.parse(b) / Decimal.parse(result.toString());
    // var v = BigInt.parse(b) ~/ BigInt.from(result);
    balance = value.toDouble().toString();
    return balance!;
  }

  factory Nft.fromJson(Map<String,dynamic> json) => _$FromJson(json);
  Map<String, dynamic> toJson() => _$ToJson(this);
}