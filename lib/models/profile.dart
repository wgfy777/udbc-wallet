import 'dart:convert';

import 'package:FlutterProject/common/encrypt_utils.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/models/coin.dart';
import 'package:FlutterProject/models/country.dart';
import 'package:FlutterProject/models/dapp.dart';
import 'package:FlutterProject/models/network.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:json_annotation/json_annotation.dart';
import 'account.dart';
import "cache_config.dart";
import 'nft.dart';
import "user.dart";

Profile _$ProfileFromJson(Map<String, dynamic> json) {
  return Profile()
    ..user = json['user'] == null? null: AppUser.fromJson(json['user'])
    ..token = json['token'] as String?
    ..phoneToken = json['phoneToken'] as String?
    ..userPhoneNumber = json['userPhoneNumber'] as String?
    ..userEmail = json['userEmail'] as String?
    ..userCountryCode = json['userCountryCode'] as String?
    ..password = json['password'] as String?
    ..offlineMsg = json['offlineMsg'] as String?
    ..theme = json['theme'] as num?
    ..changePasswordErrorTime = json['changePasswordErrorTime'] as int?
    ..balanceMap = json['balanceMap'] as dynamic
    ..cache = json['cache'] == null? null: CacheConfig.fromJson(json['cache'])
    ..showGuide = json['showGuide'] == null ? true : json['showGuide'] as bool
    ..hideMinCoin = json['hideMinCoin'] == null ? true : json['hideMinCoin'] as bool
    ..coinSortPrice = json['coinSortPrice'] == null ? true : json['coinSortPrice'] as bool
    ..useBiometrics = json['useBiometrics'] == null ? true : json['useBiometrics'] as bool
    ..notificationSwitch = json['notificationSwitch'] == null ? true : json['notificationSwitch'] as bool
    ..canLocation = json['canLocation'] == null ? true : json['canLocation'] as bool
    ..coinMap = json['coinMap'] == null ? null : CoinMap.fromJson(json['coinMap']).map
    ..nftMap = json['nftMap'] == null ? null : NftMap.fromJson(json['nftMap']).map
    ..currentNetwork = json['currentNetwork'] == null ? null : Network.fromJson(json['currentNetwork'])
    ..currentAccount = json['currentAccount'] == null ? null : Account.fromJson(json['currentAccount'])
    ..networkList = json['networkList'] == null ? null : NetworkList.fromJsonList(json['networkList']).list
    ..collectDApps = json['collectDApps'] == null ? null : DAppList.fromJsonList(json['collectDApps']).list
    ..latestDApps = json['latestDApps'] == null ? null : DAppList.fromJsonList(json['latestDApps']).list
    ..dappBannerList = json['dappBannerList'] == null ? null : json["dappBannerList"] as List
    ..dappCategoryList = json['dappCategoryList'] == null ? null : json["dappCategoryList"] as List
    ..isFirst = json['isFirst'] as bool?
    ..firstCreateType = json['firstCreateType'] as String?
    ..locale = json['locale'] as String?;
}

Map<String, dynamic> _$ProfileToJson(Profile instance) => <String, dynamic>{
  'user': instance.user,
  'token': instance.token,
  'phoneToken': instance.phoneToken,
  'theme': instance.theme,
  'cache': instance.cache,
  'locale': instance.locale,
  'showGuide': instance.showGuide,
  'canLocation': instance.canLocation,
  'userPhoneNumber': instance.userPhoneNumber,
  'userEmail': instance.userEmail,
  'userCountryCode': instance.userCountryCode,
  'notificationSwitch': instance.notificationSwitch,
  'currentNetwork': instance.currentNetwork,
  'currentAccount': instance.currentAccount?.toJson(),
  'networkList': instance.networkList,
  'collectDApps': instance.collectDApps,
  'latestDApps': instance.latestDApps,
  'coinMap': instance.coinMap,
  'nftMap': instance.nftMap,
  'password': instance.password,
  'hideMinCoin': instance.hideMinCoin,
  'useBiometrics': instance.useBiometrics,
  'coinSortPrice': instance.coinSortPrice,
  'isFirst': instance.isFirst,
  'firstCreateType': instance.firstCreateType,
  'offlineMsg': instance.offlineMsg,
  'balanceMap': instance.balanceMap,
  'dappBannerList': instance.dappBannerList,
  'dappCategoryList': instance.dappCategoryList,
  'changePasswordErrorTime': instance.changePasswordErrorTime,
};

@JsonSerializable()
class Profile {
  Profile();

  AppUser? user;
  String? token;
  String? phoneToken;
  num? theme;
  CacheConfig? cache;
  String? locale;
  bool? showGuide = true;
  bool? notificationSwitch = true;
  bool? useBiometrics = false;
  bool? hideMinCoin = false;
  bool? coinSortPrice = false;
  bool? canLocation = true;
  String? userPhoneNumber;
  String? userEmail;
  String? userCountryCode;
  String? password;
  List<Network?>? networkList;
  List<DApp?>? collectDApps;
  List<DApp?>? latestDApps;
  List? dappBannerList;
  List? dappCategoryList;
  Map<String,List<Coin?>?>? coinMap;
  Map<String,List<Nft?>?>? nftMap;
  dynamic balanceMap;
  Network? currentNetwork;
  Account? currentAccount;
  String? offlineMsg;
  String? firstCreateType;
  int? changePasswordErrorTime;
  bool? isFirst;

  factory Profile.fromJson(Map<String,dynamic> json) => _$ProfileFromJson(json);
  Map<String, dynamic> toJson() => _$ProfileToJson(this);

  List<Coin?>? getCoins(){
    return coinMap?[currentNetwork?.chainNum.toString()];
  }

  List<Nft?>? getNftList(){
    return nftMap?[currentNetwork?.chainNum.toString()];
  }

  String? getPassword(){
    if(TextUtils.isEmpty(password)){
      return null;
    }
    return EncryptUtils.decrypt(password!);
  }

  void setPassword(String? password){
    if(TextUtils.isEmpty(password)){
      return null;
    }
    password = EncryptUtils.encrypt(password!);
  }



}