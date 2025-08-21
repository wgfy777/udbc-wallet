import 'dart:convert';

import 'package:json_annotation/json_annotation.dart';
import '../common/text.dart';
import '../common/encrypt_utils.dart';
import "cache_config.dart";

Profile _$ProfileFromJson(Map<String, dynamic> json) {
  return Profile()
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
    ..firstCreateType = json['firstCreateType'] as String?
    ..locale = json['locale'] as String?;
}

Map<String, dynamic> _$ProfileToJson(Profile instance) => <String, dynamic>{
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
  'password': instance.password,
  'hideMinCoin': instance.hideMinCoin,
  'useBiometrics': instance.useBiometrics,
  'coinSortPrice': instance.coinSortPrice,
  'firstCreateType': instance.firstCreateType,
  'offlineMsg': instance.offlineMsg,
  'balanceMap': instance.balanceMap,
  'changePasswordErrorTime': instance.changePasswordErrorTime,
};

@JsonSerializable()
class Profile {
  Profile();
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
  dynamic balanceMap;
  String? offlineMsg;
  String? firstCreateType;
  int? changePasswordErrorTime;

  factory Profile.fromJson(Map<String,dynamic> json) => _$ProfileFromJson(json);
  Map<String, dynamic> toJson() => _$ProfileToJson(this);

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