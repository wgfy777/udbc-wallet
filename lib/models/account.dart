import 'dart:math';
import 'dart:typed_data';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/bitcoin_wallet.dart';
import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/tron_wallet.dart';
import 'package:FlutterProject/models/coin.dart';
import 'package:FlutterProject/models/network.dart';
import 'package:decimal/decimal.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:provider/provider.dart';
import 'package:web3dart/web3dart.dart';

import '../common/encrypt_utils.dart';
import '../common/web3_wallet.dart';
import '../states/profile_change_notifier.dart';
import 'moment.dart';

AccountList _$ListFromJson(Map<String, dynamic> json) {
  return AccountList((json['list'] as List)
      .map((e) => e == null ? null : Account.fromJson(e as Map<String, dynamic>))
      .toList());
}

Map<String, dynamic> _$ListToJson(AccountList instance) =>
    <String, dynamic>{'list': instance.list};

@JsonSerializable()
class AccountList extends Object {
  @JsonKey(name: 'list')
  List<Account?>? list;

  AccountList(this.list,);

  factory AccountList.fromJson(Map<String, dynamic> srcJson) => _$ListFromJson(srcJson);

  Map<String, dynamic> toJson() => _$ListToJson(this);
}

Account _$FromJson(Map<String, dynamic> json) {
  return Account()
    ..name = json["name"] as String?
    ..balance = json["balance"] as String?
    ..mnemonic = json["mnemonic"] as String?
    ..privateKey = json["privateKey"] as String?
    ..password = json["password"] as String?
    ..avatar = json["avatar"] as String?
    ..type = json["type"] as String?
    ..uploaded = json["uploaded"] as bool?
    ..encode = json["encode"] as bool?
    ..showBackupMnemonic = json["showBackupMnemonic"] as bool?
    ..backedUp = json["backedUp"] as bool?
    ..tronAddress = json["tronAddress"] as String?
    ..tronPrivateKey = json["tronPrivateKey"] as String?
    ..bitcoinAddress = json["bitcoinAddress"] as String?
    ..bitcoinPrivateKey = json["bitcoinPrivateKey"] as String?
    ..coinBalance = json["coinBalance"] as double?
    ..momentsNewsCount = json["momentsNewsCount"] as int?
    ..momentsNewsList = json["momentsNewsList"] as dynamic
    ..address = json["address"] as String?;
}

Map<String, dynamic> _$ToJson(Account instance) => <String, dynamic>{
  'name': instance.name,
  'address': instance.address,
  'tronAddress': instance.tronAddress,
  'bitcoinAddress': instance.bitcoinAddress,
  'balance': instance.balance,
  'privateKey': instance.privateKey,
  'mnemonic': instance.mnemonic,
  'type': instance.type,
  'uploaded': instance.uploaded,
  'avatar': instance.avatar,
  'password': instance.password,
  'encode': instance.encode,
  'tronPrivateKey': instance.tronPrivateKey,
  'bitcoinPrivateKey': instance.bitcoinPrivateKey,
  'coinBalance': instance.coinBalance,
  'momentsNewsCount': instance.momentsNewsCount,
  'momentsNewsList': instance.momentsNewsList,
  'showBackupMnemonic': instance.showBackupMnemonic,
  'backedUp': instance.backedUp,
};

@JsonSerializable()
class Account extends Object {
  Account({this.name,this.address,this.balance});

  String? name;
  String? address;
  String? tronAddress;
  String? tronPrivateKey;
  String? bitcoinAddress;
  String? bitcoinPrivateKey;
  String? balance;
  String? privateKey;
  String? mnemonic;
  String? password;
  String? type = "0"; //0普通钱包 1观察钱包
  bool? uploaded;
  bool? backedUp;
  String? avatar;
  int? unreadCount;
  bool? encode;
  double? coinBalance;
  int? momentsNewsCount;
  dynamic momentsNewsList;
  bool? showBackupMnemonic = true;

  // Uint8List? avatarBytes;

  factory Account.fromJson(Map<String,dynamic> json) => _$FromJson(json);
  Map<String, dynamic> toJson() => _$ToJson(this);



  void encodeInfo(){
    if(encode != true){
      if(password == null){
        password = Global.profile.password;
      }
      encode = true;
      if(mnemonic != null){
        mnemonic = EncryptUtils.encryptByKey(mnemonic!,password!);
      }
      if(privateKey != null){
        privateKey = EncryptUtils.encryptByKey(privateKey!,password!);
      }
      if(tronPrivateKey != null){
        tronPrivateKey = EncryptUtils.encryptByKey(tronPrivateKey!,password!);
      }
      if(bitcoinPrivateKey != null){
        bitcoinPrivateKey = EncryptUtils.encryptByKey(bitcoinPrivateKey!,password!);
      }
    }
  }

  void decodeInfo(){
    if(encode == true){
      if(mnemonic != null){
        mnemonic = EncryptUtils.decryptByKey(mnemonic!,password!);
      }
      if(privateKey != null){
        privateKey = EncryptUtils.decryptByKey(privateKey!,password!);
      }
      if(tronPrivateKey != null){
        tronPrivateKey = EncryptUtils.decryptByKey(tronPrivateKey!,password!);
      }
      if(bitcoinPrivateKey != null){
        bitcoinPrivateKey = EncryptUtils.decryptByKey(bitcoinPrivateKey!,password!);
      }
    }
  }

  String? getDecodePrivateKey({Network? network}){
    if(network == null){
      network = Global.profile.currentNetwork;
    }
    if(encode == true){

      logPrint(privateKey);
      logPrint(password);
      logPrint(Global.profile.password);
      if(password == null){
        password = Global.profile.password;
      }
      if (network?.isTron() == true) {
        if(tronPrivateKey == null){
          if(!TextUtils.isEmpty(getDecodeMnemonic())){
            tronPrivateKey = TronWallet.createPrivateKey(getDecodeMnemonic()).toString();
            tronPrivateKey = EncryptUtils.encryptByKey(tronPrivateKey!,password!);
            DBManager.saveAccount(this);
          }else{
            return null;
          }
        }
        try{
          return EncryptUtils.decryptByKey(tronPrivateKey!,password!);
        }catch(e){
          tronPrivateKey = EncryptUtils.encryptByKey(tronPrivateKey!,password!);
          DBManager.saveAccount(this);
          return EncryptUtils.decryptByKey(tronPrivateKey!,password!);
        }
      }
      if (network?.isBitcoin() == true) {
        if(bitcoinPrivateKey == null){
          if(!TextUtils.isEmpty(getDecodeMnemonic())){
            bitcoinPrivateKey = BitcoinWallet.createPrivateKey(getDecodeMnemonic()).toString();
            bitcoinPrivateKey = EncryptUtils.encryptByKey(bitcoinPrivateKey!,password!);
            DBManager.saveAccount(this);
          }else{
            return null;
          }
        }
        try{
          return EncryptUtils.decryptByKey(bitcoinPrivateKey!,password!);
        }catch(e){
          bitcoinPrivateKey = EncryptUtils.encryptByKey(bitcoinPrivateKey!,password!);
          DBManager.saveAccount(this);
          return EncryptUtils.decryptByKey(bitcoinPrivateKey!,password!);
        }
      }
      if(privateKey == null){
        if(!TextUtils.isEmpty(getDecodeMnemonic())){
          privateKey = Web3Wallet.createPrivateKey(getDecodeMnemonic()).toString();
          privateKey = EncryptUtils.encryptByKey(privateKey!,password!);
          DBManager.saveAccount(this);
        }else{
          return null;
        }
      }
      try{
        return EncryptUtils.decryptByKey(privateKey!,password!);
      }catch(e){
        privateKey = EncryptUtils.encryptByKey(privateKey!,password!);
        DBManager.saveAccount(this);
        return EncryptUtils.decryptByKey(privateKey!,password!);
      }
    }else{
      if (network?.isTron() == true) {
        if(tronPrivateKey == null){
          if(!TextUtils.isEmpty(getDecodeMnemonic())){
            tronPrivateKey = TronWallet.createPrivateKey(getDecodeMnemonic()).toString();
            DBManager.saveAccount(this);
          }else{
            return null;
          }
        }
        return tronPrivateKey;
      }
      if (network?.isBitcoin() == true) {
        if(bitcoinPrivateKey == null){
          if(!TextUtils.isEmpty(getDecodeMnemonic())){
            bitcoinPrivateKey = BitcoinWallet.createPrivateKey(getDecodeMnemonic()).toString();
            DBManager.saveAccount(this);
          }else{
            return null;
          }
        }
        return bitcoinPrivateKey;
      }
      if(privateKey == null){
        if(!TextUtils.isEmpty(getDecodeMnemonic())){
          privateKey = Web3Wallet.createPrivateKey(getDecodeMnemonic()).toString();
          DBManager.saveAccount(this);
        }else{
          return null;
        }
      }
      return privateKey;

    }
  }

  String? getDecodeMnemonic(){

    if(encode == true){
      if(mnemonic != null){
        logPrint(mnemonic);
        logPrint(password);
        logPrint(Global.profile.password);
        if(password == null){
          password = Global.profile.password;
        }
        try{
          return EncryptUtils.decryptByKey(mnemonic!,password!);
        }catch(e){
          mnemonic = EncryptUtils.encryptByKey(mnemonic!,password!);
          DBManager.saveAccount(this);
          return EncryptUtils.decryptByKey(mnemonic!,password!);
        }
      }
    }else{
      return mnemonic;
    }
  }



  Future<void> createAddressWithPrivateKey(String? privateKey) async  {
    if(tronAddress == null){
      if (Global.profile.currentNetwork?.isTron() == true) {
        tronAddress = TronWallet.createPublicAddress(privateKey);
      }
    }
    if(bitcoinAddress == null){
      if (Global.profile.currentNetwork?.isBitcoin() == true) {
        bitcoinAddress = BitcoinWallet.createPublicAddress(privateKey);
      }
    }
    if(address == null){
      address = Web3Wallet.createPublicAddress(privateKey,name: name,avatar: avatar);
      try{
        Api().addAddress(address,name,getAvatar());
      }catch(e){

      }
    }
    await DBManager.saveAccount(this);
  }

  Future<void> createAddressWithMnemonic(String? mnemonic,{String? name}) async {
    if(address == null){
      address = Web3Wallet.createPublicAddress(Web3Wallet.createPrivateKey(mnemonic),name: name,avatar: avatar);
      try{
        Api().addAddress(address,name,getAvatar());
      }catch(e){

      }
    }
    if(tronAddress == null){
      tronAddress = TronWallet.createAddress(mnemonic);
    }
    if(bitcoinAddress == null){
      bitcoinAddress = BitcoinWallet.createAddress(mnemonic);
    }
    await DBManager.saveAccount(this);
  }

  void setAddress(String? address){
    if (Global.profile.currentNetwork?.isTron() == true) {
      tronAddress = address;
    }else if (Global.profile.currentNetwork?.isBitcoin() == true) {
      bitcoinAddress = address;
    }else{
      this.address = address;
    }
  }

  String? getAddress({Network? network}){
    _syncPassword();
    if(network == null){
      network = Global.profile.currentNetwork;
    }
    if (network?.isTron() == true) {
      if(tronAddress == null){
        tronAddress = TronWallet.createAddress(getDecodeMnemonic());
        DBManager.saveAccount(this);
      }
      return tronAddress;
    }
    if (network?.isBitcoin() == true) {
      if(bitcoinAddress == null){
        bitcoinAddress = BitcoinWallet.createAddress(getDecodeMnemonic());
        DBManager.saveAccount(this);
      }
      return bitcoinAddress;
    }
    return address;
  }

  String getTagAddress(){
    if(!TextUtils.isEmpty(address)){
      return address!;
    }
    if(!TextUtils.isEmpty(tronAddress)){
      return tronAddress!;
    }
    if(!TextUtils.isEmpty(bitcoinAddress)){
      return bitcoinAddress!;
    }
    return "";
  }

  _syncPassword(){
    if(password != Global.profile.password){
      decodeInfo();
      password = Global.profile.password;
      encodeInfo();
      getDecodeMnemonic();
      getDecodePrivateKey();
      DBManager.saveAccount(this);
      if(Global.profile.currentAccount?.getAddress() == getAddress()){
        Global.profile.currentAccount = this;
        Global.saveProfile();
      }
    }
  }


  Future<double> getCoinBalance() async {
    String b = await Web3Wallet.getBalance(Global.profile.currentNetwork, this );
    // print("getCoinBalance");
    // print(b);
    coinBalance = Decimal.parse(b).toDouble();
    // print(coinBalance);
    return coinBalance!;
  }

  Coin? getMainCoin() {
    var list = Global.profile.coinMap?[Global.profile.currentNetwork!.chainNum!.toString()];
    var coin;
    list?.forEach((element) {
      if(element?.coinType == 1){
        coin = element;
      }
    });
    return coin;
  }

  bool isSupportNetwork(Network? network){
    if(!TextUtils.isEmpty(getDecodeMnemonic())){
      return true;
    }
    if (!TextUtils.isEmpty(getDecodePrivateKey(network:network))) {
      return true;
    }
    if (!TextUtils.isEmpty(getAddress(network: network))) {
      return true;
    }
    return false;
  }


  void getMomentsMsgCount() async {
    try{
      var result = await Api().friendCircleMsgCount(address: address);
      if(result["count"] > 0){

      }
      momentsNewsCount = result["count"];
      momentsNewsList = result["list"];
      Provider.of<UserModel>(getCurrentContext(), listen: false).account = Global.profile.currentAccount;
    }catch(e){

    }
  }

  String? getAvatar(){
    if(TextUtils.isEmpty(avatar)){
      print("createAvatar");
      var number = Random().nextInt(Global.avatarCount);
      if(number == 0){
        number = 1;
      }
      avatar = "${number}";
      if(!TextUtils.isEmpty(address)){
        Api().userUpdate(address, name, avatar);
        DBManager.saveAccount(this);
        Global.saveProfile();
      }
      return avatar;
    }
    return avatar;
  }

}