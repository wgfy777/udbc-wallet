import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:FlutterProject/common/bottom_sheet.dart';
import 'package:FlutterProject/common/country_code.dart';
import 'package:FlutterProject/common/ethereum_network.dart';
import 'package:FlutterProject/common/ethereum_token.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/country.dart';
import 'package:FlutterProject/models/session.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:FlutterProject/widgets/tab_item.dart';
import 'package:launch_app_store/launch_app_store.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/style/style_holder.dart';
import '../models/account.dart';
import '../models/network.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class UseSettingScreen extends StatefulWidget {

  @override
  State createState() => new _UseSettingScreenState();

}

class _UseSettingScreenState extends State<UseSettingScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  final LocalAuthentication auth = LocalAuthentication();

  bool? useBiometrics = Global.profile.useBiometrics;
  List languages = [];
  Map<String,dynamic> languageMap = {};

  @override
  void initState() {
    languages.add({"key":"zh-CN","value":"中文（简体）"});
    languages.add({"key":"zh-HK","value":"中文（繁体）"});
    languages.add({"key":"en-US","value":"English"});
    languages.add({"key":"ja-JP","value":"Japanese"});
    languages.add({"key":"ko-KR","value":"Korean"});
    languages.forEach((element) {
      languageMap[element["key"]] = element["value"];
    });
    super.initState();
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: Appbar(
          title: LanguageLocalizations.of(context).safe_setting,
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: Column(
              children: [
                SwitchTabItem(title: LanguageLocalizations.of(context).face_fingerprint.replaceAll("?", ""),switchValue: useBiometrics, onCharged: (value) async {
                  setState(() {
                    useBiometrics = value;
                  });
                  if(Global.profile.useBiometrics == true && !value){
                    try {
                      var didAuthenticate = await auth.authenticate(
                          localizedReason: LanguageLocalizations.of(context).authorize_use_biometrics,
                          options: const AuthenticationOptions(biometricOnly: true));
                      if(!didAuthenticate){
                        showError(context, LanguageLocalizations.of(context).verification_failed);
                        setState(() {});
                      }else{
                        Global.profile.useBiometrics = false;
                        setState(() {
                          useBiometrics = false;
                        });
                        Global.saveProfile();
                      }
                    } on PlatformException {
                      showError(context, LanguageLocalizations.of(context).verification_failed);
                      setState(() {});
                    }
                  }else if(Global.profile.useBiometrics == false && value){
                    showIdentityVerification(context,onResult: (value) async {
                      if(value == null){
                        setState(() {
                          useBiometrics = !useBiometrics!;
                        });
                        return;
                      }
                      try {
                        var didAuthenticate = await auth.authenticate(
                            localizedReason: LanguageLocalizations.of(context).authorize_use_biometrics,
                            options: const AuthenticationOptions(biometricOnly: true));
                        if(!didAuthenticate){
                          showError(context, LanguageLocalizations.of(context).verification_failed);
                          setState(() {});
                        }else{
                          Global.profile.useBiometrics = true;
                          setState(() {
                            useBiometrics = true;
                          });
                          Global.saveProfile();
                        }
                      } on PlatformException {
                        showError(context, LanguageLocalizations.of(context).device_not_support_biometrics);
                        setState(() {
                          useBiometrics = false;
                        });
                      }
                    });

                  }
                }),
                TabItem(title: LanguageLocalizations.of(context).change_password, onTap: () async {

                  Navigator.of(context).pushNamed("password_change");

                }),
                // TabItem(title: LanguageLocalizations.of(context).monetary_unit, tap: (){
                //
                // }),
                // TabItem(icon: Image.asset("images/icon_clear.png",color: ColorHolder.icon),title: LanguageLocalizations.of(context).clear_all_history, onTap: (){
                //   showConfirmModalBottomSheet(context, LanguageLocalizations.of(context).clear_all_history_tip,callback:() async {
                //     showIdentityVerification(context,onResult: (value) async {
                //       await DBManager.removeUserMessages(Global.profile.currentAccount!.address!);
                //       Session session = Session();
                //       session.event = 4;
                //       WebSocketManager.sendSessionNotification(session);
                //     });
                //   });
                // }),
              ],
            ),
          ),

        )
    );

  }

  String getCountry(){
    var c = "";
    var cc = Global.profile.locale?.split("-");
    CountryCode.items.forEach((element) {
      if(element["code"] == cc![1]){
        c = element["name"];
      }
    });
    return c;
  }


  void getAppVersion() async {
    try{
      if(Platform.isIOS){
        await LaunchReview.launch(androidAppId: Global.packageInfo!.packageName, iOSAppId: Global.iOSAppId);
        return;
      }

      showLoading(context);
      var result = await Api(context).appVersion(Platform.isIOS ? "ios" : "android");
      Navigator.of(context).pop();
      print("buildNumber: ${Global.packageInfo?.buildNumber}");
      if(result["versionNum"] <= num.parse(Global.packageInfo!.buildNumber)){
        showSuccess(context, LanguageLocalizations.of(context).already_last_version);
        return;
      }
      // result["downloadUrl"] = "https://www.goodlucktrading.net/downloads/juuce/app-release.apk";

      await launch(result["downUrl"]);

    }catch(e){
      Navigator.of(context).pop();
    }
  }



}
