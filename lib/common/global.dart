import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../i10n/localization_intl.dart';
import '../main.dart';
import '../models/cache_config.dart';
import '../models/profile.dart';
import 'db_manager.dart';
import 'encrypt_utils.dart';
import 'net_cache.dart';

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

  static bool isLogin = true;

  static bool isHMS = EnvironmentConfig.APP_CHANNEL == "HMS" && !Platform.isIOS;

  static SmsService smsService = SmsService.AET;

  static String? systemLocale = "";

  static String countryCode = profile.userCountryCode ?? "+86";

  static String country = "CN";

  static String baseURL = Global.isRelease ? "http://sitcdbk.acubk.com" : "http://sitcdbk.acubk.com";

  static String defaultToken = "0xb93c3f8a4165a3371c0c4ec7325dfcbfd3f2007a";

  static String appSecret = "AETSWAP5A19E562C83317C20FC02C86E";

  static String web3Url = "";

  static String wechatAppId = "";

  static String wechatUniversalLink = "";

  static String iOSAppId = "388497605";

  static String? pushToken;

  static const String packageName = "com.tokenbuff.wallet";

  static const String appName = "Crypto Bank";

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

  static bool shuffleNumericKey = false;




  static List languages = [
    {"key":"en-US","value":"English"},
    {"key":"zh-CN","value":"中文（简体）"},
    {"key":"zh-HK","value":"中文（繁体）"},
  ];

  // 可选的主题列表
  static List<MaterialColor> get themes => _themes;

  // 是否为release版
  static bool get isRelease => bool.fromEnvironment("dart.vm.product");

  //初始化全局信息，会在APP启动时执行
  //初始化全局信息，会在APP启动时执行
  static Future init() async {
    WidgetsFlutterBinding.ensureInitialized();
    // FirebaseCore.getInstance()?.init();
    await DBManager.init();
    _prefs = await SharedPreferences.getInstance();


    // await DBManager.removeAllUserConfig();

    // var _profile = _prefs?.getString("profile");
    // String? _profile = await DBManager.getAllConfig() as String?;
    Profile? _profile = await DBManager.getProfile();
    if (_profile != null) {
      profile = _profile;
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
      DBManager.saveProfile(Global.profile);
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