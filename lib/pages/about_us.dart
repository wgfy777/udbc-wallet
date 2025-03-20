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
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/country.dart';
import 'package:FlutterProject/models/token.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:FlutterProject/widgets/tab_item.dart';
import 'package:flutter/services.dart';
import 'package:launch_app_store/launch_app_store.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../widgets/appbar.dart';


class AboutUsScreen extends StatefulWidget {

  @override
  State createState() => new _AboutUsScreenState();

}

class _AboutUsScreenState extends State<AboutUsScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();


  @override
  void initState() {
    super.initState();
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        appBar: Appbar(
          title: LanguageLocalizations.of(context).about_us,
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(height: 40,),
                Image.asset("images/icon_logo.png",width: 60,height: 60,),
                Container(height: 10,),
                Text(LanguageLocalizations.of(context).title,style: Constant.titleText,),
                Container(height: 2,),
                Text("V"+Global.packageInfo!.version + "_" + Global.packageInfo!.buildNumber ,style: Constant.subText,),
                Container(height: 40,),
                Container(
                  color: ColorStyle.cardBackgroundColor,
                  child: TabItem(title: LanguageLocalizations.of(context).user_agreement, onTap: (){
                    Global.toUserAgreement(context);
                  }),
                ),
                Container(height: 1,color: ColorHolder.line,),
                Container(
                  color: ColorStyle.cardBackgroundColor,
                  child: TabItem(title: LanguageLocalizations.of(context).tokenbuff_email,rightSubTitle:Global.email, onTap: (){
                    Clipboard.setData(ClipboardData(text: Global.email ?? ""));
                    showSuccess(context, LanguageLocalizations.of(context).copy_success);
                  }),
                ),
                Container(height: 1,color: ColorHolder.line,),
                Container(height: 20,),
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.only(left: 15),
                  child: Text(LanguageLocalizations.of(context).official_channels),
                ),
                Container(height: 40,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    createChannel("Twitter", "images/icon_twitter.png", (){
                      Navigator.of(context!).pushNamed("dapp_browser",arguments: {"url":"https://x.com/tokenbuffwallet"});

                    }),
                    // createChannel("Discord", "images/icon_discord.png", (){
                    //
                    // }),
                    // createChannel("Medium", "images/icon_medium.png", (){
                    //
                    // }),
                    // createChannel("Github", "images/icon_github.png", (){
                    //
                    // }),
                  ],
                )

              ],
            ),
          ),

        )
    );

  }

 Widget createChannel(String name,String icon,onTap){
    return GestureDetector(
      onTap:onTap,
      child: Column(
        children: [
          Image.asset(icon),
          Container(height: 10,),
          Text(name,style: TextStyle(fontSize: 14),),
        ],
      ),
    );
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
