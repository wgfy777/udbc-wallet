import 'dart:convert';
import 'dart:io';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/net_cache.dart';
import 'package:FlutterProject/common/tron_wallet.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/main.dart';
import 'package:FlutterProject/models/moment.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../i10n/localization_intl.dart';
import '../models/account.dart';
import '../models/cache_config.dart';
import '../models/profile.dart';
import '../models/session.dart';
import 'bitcoin_wallet.dart';
import 'db_manager.dart';
import 'encrypt_utils.dart';
import 'engagelab_service.dart';
import 'firebase_core.dart';

const _themes = <MaterialColor>[
  Colors.blue,
  Colors.cyan,
  Colors.teal,
  Colors.green,
  Colors.red,
];

enum SmsService{
  HMS,FIREBASE,AET
}

class Global {


  static SharedPreferences? _prefs;
  static PackageInfo? packageInfo;
  static Profile profile = Profile();
  // 网络缓存对象
  static NetCache netCache = NetCache();

  static bool isUpgrade = false;

  static ValueNotifier<bool> chatLoadingNotifier = ValueNotifier(false);
  static bool get chatLoading => chatLoadingNotifier.value;
  static set chatLoading(bool value) {
    chatLoadingNotifier.value = value;
  }

  static bool isPhoneNumberRegister = true;

  static bool isHMS = EnvironmentConfig.APP_CHANNEL == "HMS" && !Platform.isIOS;

  static SmsService smsService = SmsService.AET;

  static String? systemLocale = "";

  static String countryCode = profile.userCountryCode ?? "+86";

  static String country = "CN";

  // static String baseURL = Global.isRelease ? "https://app.ssswallet.com" : "https://app.ssswallet.com";
  static String baseURL = Global.isRelease ? "https://app.tokenbuff.com" : "https://app.tokenbuff.com";

  static String serviceTelephone = "+8613051062165";

  static String email = "admin@tokenbuff.com";

  static String facebookAccount = "tokenbuff@gmail.com";

  static String whatappAccount = "tokenbuff@gmail.com";

  static String defaultToken = "AETSWAP6E76DC6666C8F991EEB497E18";

  static String appSecret = "AETSWAP5A19E562C83317C20FC02C86E";

  static String web3Url = "";

  static String wechatAppId = "";

  static String wechatUniversalLink = "";

  static String iOSAppId = "388497605";

  static Session? currentSession;

  static String? pushToken;

  static const String packageName = "com.tokenbuff.wallet";

  static const String appName = "TOKENBUFF";

  static const bool hideScreen = false;

  static const String fontFamily = "MiSansRegular";

  static const int avatarCount = 116;

  static BuildContext? homeContext;

  static const String agoraAppId = "8e278c3c582f4c16975108fde010d5ca";
  static const String agoraToken = "007eJxTYKi4J5Dw0m/3X33p0L/fFGyfnWLx2iIYJsn5z5ZHOOLJdTMFBrPkxNQk00RDQ0NjQxPLlCTLFCNjE+MkM0uzVDPjVFOL06HaaQ2BjAx3TXyYGBkgEMRnZcjJLEs1YmAAABJPHfM=";
  static const String agoraChannelId = "live2";


  static const String engagelabKey = "dde4cca1a25bff1697c0c05c";
  static const String engagelabChannle = "developer";
  static String? engagelabNotificationMessage;

  static bool? isCalling;

  static bool shuffleNumericKey = false;

  static List<Session>? sessions = [];

  static List<Moment?> tempMoments = [];

  static Moment? draftMoment;




  static List languages = [
    {"key":"en-US","value":"English"},
    {"key":"zh-CN","value":"中文（简体）"},
    {"key":"zh-HK","value":"中文（繁体）"},
    // {"key":"ja-JP","value":"Japanese"},
    // {"key":"ko-KR","value":"Korean"},
  ];

  // 可选的主题列表
  static List<MaterialColor> get themes => _themes;

  // 是否为release版
  static bool get isRelease => bool.fromEnvironment("dart.vm.product");

  //初始化全局信息，会在APP启动时执行
  static Future init() async {
    WidgetsFlutterBinding.ensureInitialized();
    // FirebaseCore.getInstance()?.init();
    await DBManager.init();
    _prefs = await SharedPreferences.getInstance();


    // await DBManager.removeAllUserConfig();

    // var _profile = _prefs?.getString("profile");
    // String? _profile = await DBManager.getAllConfig() as String?;
    String? _profile = await DBManager.getUserConfig(DBManager.KEY_PROFILE, "Public") as String?;
    if (_profile != null) {
      try {
        profile = Profile.fromJson(jsonDecode(_profile));
      } catch (e) {
        print(e);
      }
    }
    EngagelabService().initPlatformState();


    print("-----");
    // print(simplifyTokenAmount("1.55555555"));

    // var encrypt = EncryptUtils.encrypt('{"address":"123"}');
    // print(encrypt);
    // print(EncryptUtils.decrypt("7WQT1UhrK6tJK3Hef3cE3jb4AcMXtXS/WEHKH3lbbVoOGodDocHh3gaiSmhbV7oB6uUgxWWnA4uBWK6cpbezeKeYrvZ2ocGDWMTDgPKI/0lL9S+tVZj/gdaBLg9G4xHzfbVlC9BCOLhuDz1CU5GWzQJB8k2LC4EtcV9C8nRl9XnJ8gvRaR4+PkhwaQBuLhBiXS1HIiBhHX3X/pUaUOdgX6Lt8aN+GR34unZe8kiJ2/4="));
    // logPrint(profile.currentAccount?.getDecodePrivateKey()?.length.toString());
    // logPrint("offlineMsg");
    // logPrint(profile.offlineMsg);
    // var btcAddress = BitcoinWallet.createAddress(profile.currentAccount?.getDecodeMnemonic());
    // var btcPK = BitcoinWallet.createPrivateKey(profile.currentAccount?.getDecodeMnemonic());
    // var txId = BitcoinWallet.sendTransaction(BitcoinWallet.rpcUrl, profile.currentAccount, "1JnjEfzFin9T64pDs4pBUxUKG97QeQMtq8", "0.00005");
    // logPrint("btcAddress");
    // logPrint("${BitcoinWallet.createTaprootAddress(profile.currentAccount?.getDecodeMnemonic())}");
    // BitcoinWallet.getBalanceV2();
    // logPrint(btcAddress);
    // logPrint(btcPK);
    // logPrint(profile.currentAccount?.getDecodeMnemonic());
    // var address = profile.currentAccount?.getAddress();
    // logPrint("TronWallet");
    // logPrint(address);
    // logPrint(Web3Wallet.createPrivateKey(profile.currentAccount!.getDecodeMnemonic()));
    // logPrint(profile.currentAccount?.getDecodePrivateKey());
    // logPrint(TronWallet.createAddress(profile.currentAccount!.getDecodeMnemonic()!));
    // var balance = await TronWallet.getBalance(profile.currentNetwork?.rpcUrl,address);
    // // var balance2 = await TronWallet.getTokenBalance(profile.currentAccount,"TF17BgPaZYbz8oxbjhriubPDsA7ArKoLX3");
    // logPrint(balance);
    // var privateKey = TronWallet.getPrivateKey(profile.currentAccount?.getDecodeMnemonic());
    // logPrint("PrivateKey");
    // logPrint(privateKey);

    // if(profile.networkList == null){
    //   profile.networkList = EthereumNetwork().list;
    // }

    // if(profile.currentNetwork == null){
    //   profile.currentNetwork = profile.networkList![0];
    // }

    if(profile.currentAccount == null){
      List<Object?>? list = await DBManager.getConfig(DBManager.KEY_ACCOUNT);
      if(list != null && list.length > 0){
        if(list[0] is String){
          profile.currentAccount = Account.fromJson(jsonDecode(list[0] as String));
        }
      }
    }

    // 如果没有缓存策略，设置默认缓存策略
    profile.cache = profile.cache ?? CacheConfig()
      ..enable = true
      ..maxAge = 3600
      ..maxCount = 100;

    packageInfo = await PackageInfo.fromPlatform();

    //初始化网络请求相关配置
//    Git.init();
  }

  // 持久化Profile信息
  static saveProfile() async {
    try{
      DBManager.saveUserConfig(DBManager.KEY_PROFILE,jsonEncode(Global.profile.toJson()), "Public");
      if(Global.profile.currentAccount != null && Global.profile.currentAccount?.address != null){
        Global.profile.currentAccount?.encodeInfo();
        await DBManager.saveAccount(Global.profile.currentAccount);
      }
    }catch(e){
      print(e);
    }
    // _prefs?.setString("profile", jsonEncode(profile.toJson()));
  }


  static toUserAgreement(BuildContext? context){
    // Navigator.of(context!).pushNamed("user_agreement");
    Navigator.of(context!).pushNamed("webview", arguments: {
      'title': LanguageLocalizations.of(context).user_agreement,
      'url': Global.userAgreementURL()
    });
  }

  static userAgreementURL(){
    if(Global.profile.locale == 'zh-CN'){
      return "${Global.baseURL}/user_agreement_zh-CN.html";
    }else{
      return "${Global.baseURL}/user_agreement_en-US.html";
    }
  }

  static userTermsURL(){
    return "https://cosmiccipher.com/terms.html";
  }

  static privacyPolicyURL(){
    return "https://cosmiccipher.com/privacy.html";
  }




}