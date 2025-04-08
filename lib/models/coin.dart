import 'dart:convert';
import 'dart:math';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/models/account.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

import '../common/api.dart';
import '../common/global.dart';
import 'network.dart';

CoinMap _$MapFromJson(Map<String, dynamic> json) {
  print(jsonEncode(json));
  Map<String,List<Coin?>?> map = {};
  json.forEach((key, value) {
    List<Coin?>? list = [];
    if(value is List){
      value.forEach((element) {
        Coin coin = Coin.fromJson(element as Map<String, dynamic>);
        list.add(coin);
      });
    }
    map[key] = list;
  });
  return CoinMap(map);
}

CoinList _$ListFromJson(Map<String, dynamic> json) {
  return CoinList((json['list'] as List)
      .map((e) => e == null ? null : Coin.fromJson(e as Map<String, dynamic>))
      .toList());
}

CoinList _$ListFromJsonList(List<dynamic> json) {
  return CoinList((json)
      .map((e) => e == null ? null : Coin.fromJson(e as Map<String, dynamic>))
      .toList());
}

Map<String, dynamic> _$ListToJson(CoinList instance) =>
    <String, dynamic>{'list': instance.list};

Map<String, dynamic> _$MapToJson(CoinMap instance) =>
    <String, dynamic>{'map': instance.map};

@JsonSerializable()
class CoinMap extends Object {
  @JsonKey(name: 'map')
  Map<String,List<Coin?>?> map;

  CoinMap(this.map,);

  factory CoinMap.fromJson(Map<String, dynamic> srcJson) => _$MapFromJson(srcJson);

  Map<String, dynamic> toJson() => _$MapToJson(this);
}

@JsonSerializable()
class CoinList extends Object {
  @JsonKey(name: 'list')
  List<Coin?>? list;

  CoinList(this.list,);

  factory CoinList.fromJson(Map<String, dynamic> srcJson) => _$ListFromJson(srcJson);

  factory CoinList.fromJsonList(List<dynamic> srcJson) => _$ListFromJsonList(srcJson);

  Map<String, dynamic> toJson() => _$ListToJson(this);
}

Coin _$FromJson(Map<String, dynamic> json) {
  return Coin()
    ..img = json["img"] as String?
    ..coin = json["coin"] as String?
    ..balance = json["balance"] as String?
    ..contractAddress = json["contractAddress"] as String?
    ..coinProtocol = json["coinProtocol"] as String?
    ..chainNum = json["chainNum"] as int?
    ..coinType = json["coinType"] as int?
    ..decimalNum = json["decimalNum"] as int?
    ..maxLimit = json["maxLimit"] as int?
    ..usdtPrice = json["usdtPrice"] as double?
    ..usable = json["usable"] as bool?
    ..color = json["color"] as int?
    ..networkColor = json["networkColor"] as int?
    ..addTokenTime = json["addTokenTime"] as int?;
}

Map<String, dynamic> _$ToJson(Coin instance) => <String, dynamic>{
  'img': instance.img,
  'coin': instance.coin,
  'balance': instance.balance,
  'contractAddress': instance.contractAddress,
  'coinProtocol': instance.coinProtocol,
  'explorerUrl': instance.explorerUrl,
  'chainNum': instance.chainNum,
  'coinType': instance.coinType,
  'decimalNum': instance.decimalNum,
  'usdtPrice': instance.usdtPrice,
  'usable': instance.usable,
  'color': instance.color,
  'networkColor': instance.networkColor,
  'maxLimit': instance.maxLimit,
  'addTokenTime': instance.addTokenTime,
};

@JsonSerializable()
class Coin extends Object {
  Coin();

  String? img;
  String? coin;
  String? balance;
  String? contractAddress;
  String? coinProtocol;
  String? explorerUrl;
  int? chainNum;
  int? coinType;
  int? decimalNum;
  int? maxLimit;
  double? usdtPrice;
  bool? usable;
  int? color;
  int? networkColor;
  int? addTokenTime = 0;


  GlobalKey key = GlobalKey();

  String getUSDTTotal(){
    // print("balance $balance");
    // print("usdtPrice $usdtPrice");
    return (double.parse(balance ?? "0.0") * (usdtPrice ?? 0.0)).toStringAsFixed(2);
  }

  String toUSDT(String? amount){
    // print("balance $balance");
    // print("usdtPrice $usdtPrice");
    return (double.parse(amount ?? "0.0") * (usdtPrice ?? 0.0)).toStringAsFixed(2);
  }

  double getUsdtPrice(){
    return usdtPrice ?? 0;
  }

  void setCacheBalance(){
    if(Global.profile.balanceMap == null){
      Global.profile.balanceMap = {};
    }
    Global.profile.balanceMap["${Global.profile.currentAccount?.getAddress()}_${Global.profile.currentNetwork!.chainNum!.toString()}_${coin}"] = balance ?? "0.0";
    Global.saveProfile();
  }

  String getCacheBalance({Account? account}){
    if(account == null){
      account = Global.profile.currentAccount;
    }
    if(Global.profile.balanceMap == null){
      Global.profile.balanceMap = {};
    }
    // logPrint("chainNumchainNumchainNum");
    // logPrint("${chainNum?.toString()}");
    balance = Global.profile.balanceMap["${account?.getAddress()}_${Global.profile.currentNetwork!.chainNum!.toString()}_${coin}"];
    return balance ?? "0.0";
  }


  Future<String> getBalance(Network? network,Account? account) async {
    if(coinType == 1){
      var coin = await Api().coinMain(Global.profile.currentNetwork!.chainNum);
      usdtPrice = coin?.usdtPrice;
      String b = await Web3Wallet.getBalance(network, account );
      balance = Decimal.parse(b).toString();
      return balance!;
    }else{
      var coinInfo = await Api().coinInfoV1(contractAddress,Global.profile.currentNetwork!.chainNum);
      usdtPrice = coinInfo["usdtPrice"];
      String b = await Web3Wallet.getTokenBalance(network, account,contractAddress);
      num result = pow(10, decimalNum!);
      var value = Decimal.parse(b) / Decimal.parse(result.toString());
      // var v = BigInt.parse(b) ~/ BigInt.from(result);
      balance = value.toDouble().toString();
      return balance!;
    }
  }

  factory Coin.fromJson(Map<String,dynamic> json) => _$FromJson(json);
  Map<String, dynamic> toJson() => _$ToJson(this);
}