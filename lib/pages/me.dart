import 'dart:async';
import 'dart:io';
import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/tron_wallet.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/refresh_list_view.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:launch_app_store/launch_app_store.dart';
import 'package:provider/provider.dart';
import 'package:flutter/widgets.dart';
import 'package:random_avatar/random_avatar.dart';
import 'package:url_launcher/url_launcher.dart';

import '../common/api.dart';
import '../common/bottom_sheet.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/block_chain_pixel_avatar.dart';
import '../widgets/tab_item.dart';


class MeScreen extends StatefulWidget {

  @override
  State createState() => _MeScreenState();

}

class _MeScreenState extends State with RouteAware, WidgetsBindingObserver,AutomaticKeepAliveClientMixin,TickerProviderStateMixin   {


  List languages = [];
  Map<String,dynamic> languageMap = {};
  dynamic appInfo;

  @override
  void initState() {
    languages.add({"key":"zh-CN","value":"中文（简体）"});
    languages.add({"key":"zh-HK","value":"中文（繁体）"});
    languages.add({"key":"en-US","value":"English"});
    languages.add({"key":"ja-JP","value":"Japanese"});
    languages.add({"key":"ko-KR","value":"Korean"});
    languages.add({"key":"nl-NL","value":"Nederlanden"});
    languages.add({"key":"ms-MY","value":"Malaysia"});
    languages.add({"key":"fr-FR","value":"Français"});
    languages.add({"key":"id-ID","value":"Bahasa Indonesia"});
    languages.add({"key":"vi-VN","value":"Tiếng Việt"});
    languages.forEach((element) {
      languageMap[element["key"]] = element["value"];
    });
    getAppVersion();
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserModel>(
        builder: (BuildContext? context, UserModel? user, Widget? child) {
      return Scaffold(
        backgroundColor: ColorStyle.white,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          child: SingleChildScrollView(
            child: Container(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Container(
                    padding: EdgeInsets.all(Constant.pagePadding),
                    width: double.infinity,
                    color: ColorStyle.white,
                    child: Column(
                      children: [
                        Container(height: 70,),
                        Row(
                          children: [
                            GestureDetector(
                              child: Container(
                                child: Stack(
                                  children: [
                                    AccountAvatar(user!.account,width: 60,height: 60),
                                    Align(
                                      child: Image.asset("images/icon_camera_photo.png"),
                                    )
                                  ],
                                  alignment: Alignment.bottomRight,
                                ),
                                // child: RandomAvatar(user!.account!.address!, height: 50, width: 50),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(50),
                                    border: Border.all(color: ColorStyle.white,width: 1)
                                ),
                              ),
                              onTap: (){
                                selectAvatar(context!, Global.profile.currentAccount, (value){

                                });
                              },
                            ),
                            Container(width: 15,),
                            Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    GestureDetector(
                                      child: Container(
                                        color: Colors.transparent,
                                        child:  Row(
                                          children: [
                                            Text("${user.account?.name?.substring(0,user.account!.name!.length > 10 ? 10 : user.account?.name!.length)}",style: TextStyle(color: ColorStyle.mainTextColor,fontWeight: FontWeight.bold,fontSize: 20),),
                                            Container(width: 5,),
                                            Image.asset("images/icon_edit_text.png",width: 18,height: 18,color: ColorStyle.themeColor,),
                                          ],
                                        ),
                                      ),
                                      onTap: (){
                                        showEnterText(
                                            context,
                                            content: user.account?.name,
                                            autofocus: true,
                                            title: LanguageLocalizations.of(context).change_wallet_name,
                                            hintText: LanguageLocalizations.of(context).please_enter_wallet_name,
                                            onConfirm: (value) async {
                                              try{
                                                showLoading(context);
                                                await Api(context).userUpdate(user.account?.address, value, user.account?.avatar);
                                                user.account?.name = value;
                                                Provider.of<UserModel>(context!, listen: false).account = user.account;
                                                DBManager.saveAccount(user.account);
                                                Navigator.of(context).pop();
                                              }catch(e){
                                                Navigator.of(context!).pop();
                                              }
                                            }
                                        );
                                      },
                                    ),

                                    Row(
                                      children: [
                                        Text(TextUtils.simplifyAddress2(user.account?.getAddress()),maxLines: 1,style: TextStyle(color: ColorStyle.subTextColor,fontSize: 14,),),
                                        Container(width: 10,),
                                        GestureDetector(
                                          child: Image.asset("images/icon_copy.png",color: ColorStyle.subTextColor,),
                                          onTap: (){
                                            Clipboard.setData(ClipboardData(text:user.account!.getAddress()!));
                                            showSuccess(context, LanguageLocalizations.of(context).copy_success);
                                          },
                                        )
                                      ],
                                    )
                                  ],
                                )
                            ),
                            GestureDetector(
                              child: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                    color: ColorStyle.themeColor.withAlpha(50),
                                    borderRadius: BorderRadius.circular(10)
                                ),
                                child: Image.asset("images/icon_qrcode.png",color: ColorStyle.themeColor,),
                              ),
                              onTap: (){
                                Navigator.of(context!).pushNamed("personal_qrcode");
                              },
                            ),
                            Container(width: 15,)
                          ],
                        ),
                        Container(height: 30,),
                      ],
                    ),
                  ),
                  Container(height: 10,color: ColorStyle.editTextBackgroundColor,),

                  TabItem(title: LanguageLocalizations.of(context).wallet_manage,icon: Image.asset("images/icon_setting_wallet.png"), onTap: (){
                    Navigator.of(context!).pushNamed("wallet_manage");
                    // Navigator.of(context!).pushNamed("import_wallet");
                    // TronWallet.getBalance(TronWallet.rpcUrl,"TRF4CpPvVtDGcQ5E6BdN3mEWwb77dXFTKb");
                    // TronWallet.sendTransactionV2("https://api.trongrid.io", user.account, "TWHQ7qGJ1mTChkGwn1J33h3UkSf5DCbqwY", "0.1");

                  }),
                  Container(height: 10,color: ColorStyle.editTextBackgroundColor,),
                  TabItem(title: LanguageLocalizations.of(context).safe_setting,icon: Image.asset("images/icon_setting_safe.png"), onTap: (){
                    Navigator.of(context!).pushNamed("use_setting");
                  }),
                  TabItem(title: LanguageLocalizations.of(context).language,icon: Image.asset("images/icon_language.png"), onTap: (){
                    showSelectLanguage(context, LanguageLocalizations.of(context).select_language, languages, (value){
                      Provider.of<LocaleModel>(context!, listen: false).locale = value;
                      setState(() {});
                    });
                  }),
                  TabItem(title: LanguageLocalizations.of(context).invite_friend,icon: Image.asset("images/icon_gift.png"), onTap: (){
                    Navigator.of(context!).pushNamed("promotion_poster");
                  }),
                  // _createItem("images/icon_setting_help.png", LanguageLocalizations.of(context).help_feedback, () {
                  //
                  // }),
                  // _createItem("images/icon_setting_book.png", LanguageLocalizations.of(context).newbie_guide, () {
                  //
                  // }),

                  TabItem(title: LanguageLocalizations.of(context).about_us,icon: Image.asset("images/icon_setting_agreement.png"), onTap: (){
                    Navigator.of(context!).pushNamed("about_us");
                  }),

                  TabItem(title: LanguageLocalizations.of(context).check_update,showRedDot: appInfo != null && appInfo["versionNum"] > num.parse(Global.packageInfo!.buildNumber),icon: Image.asset("images/icon_upgrade.png"), onTap: (){
                    getAppVersion(click: true);
                  }),

                ],
              ),
            ),
          ),
        ),
      );
    });
  }


  Widget _createItem(String icon,String title,GestureTapCallback onTap){
    return GestureDetector(
      child: Container(
        height: 50,
        color: ColorStyle.white,
        child: Row(
          children: [
            Image.asset(icon),
            Container(width: 10,),
            Text(title),
            Expanded(child: Container()),
            Icon(Icons.navigate_next,color: ColorStyle.mainTextColor,),
          ],
        ),
      ),
      onTap: onTap,
    );
  }


  void getAppVersion({bool? click}) async {
    try{

      if(appInfo == null){
        var result = await Api(context).appVersion(Platform.isIOS ? "ios" : "android");
        setState(() {
          appInfo = result;
        });
      }
      if(appInfo["versionNum"] <= num.parse(Global.packageInfo!.buildNumber)){
        if(click == true){
          showSuccess(context, LanguageLocalizations.of(context).already_last_version);
        }
        return;
      }
      if(click == true){
        await LaunchReview.launch(androidAppId: Global.packageInfo!.packageName, iOSAppId: Global.iOSAppId);
        return;
      }
      // result["downloadUrl"] = "https://www.goodlucktrading.net/downloads/juuce/app-release.apk";

      if(click == true){
        await launch(appInfo["downUrl"]);
      }

    }catch(e){

    }
  }


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  bool get wantKeepAlive => true;


}
