import 'dart:async';
import 'dart:io';
import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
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
import '../common/dapp_service.dart';
import '../common/style/common_style.dart';
import '../common/text.dart';
import '../common/websocket_manager.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/appbar.dart';
import '../widgets/block_chain_pixel_avatar.dart';
import '../widgets/tab_item.dart';


class SettingsScreen extends StatefulWidget {

  @override
  State createState() => _SettingsScreenState();

}

class _SettingsScreenState extends State with RouteAware, WidgetsBindingObserver,AutomaticKeepAliveClientMixin,TickerProviderStateMixin   {


  Map<String,dynamic> languageMap = {};
  dynamic appInfo;

  @override
  void initState() {
    // languages.add({"key":"nl-NL","value":"Nederlanden"});
    // languages.add({"key":"ms-MY","value":"Malaysia"});
    // languages.add({"key":"fr-FR","value":"Français"});
    // languages.add({"key":"id-ID","value":"Bahasa Indonesia"});
    // languages.add({"key":"vi-VN","value":"Tiếng Việt"});
    Global.languages.forEach((element) {
      languageMap[element["key"]] = element["value"];
    });
    getAppVersion();
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserModel>(
        builder: (BuildContext context, UserModel user, Widget? child) {
          return Scaffold(
            backgroundColor: ColorHolder.background,
            body: Container(
              width: double.infinity,
              height: double.infinity,
              child: SingleChildScrollView(
                child: Container(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.max,
                    children: [

                      // Container(height: 50),
                      //
                      // Container(
                      //   margin: EdgeInsets.only(left: 15),
                      //   child: Text(LanguageLocalizations.of(context).web3_wallet,style: TextStyle(fontSize: 24,fontWeight: FontWeight.bold),),
                      // ),

                      Container(height: 60),
                      Container(
                        padding: EdgeInsets.all(Constant.pagePadding),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AccountAvatar(user?.account,width: 60,height: 60,radius: 10),
                            Container(width: 15,),
                            Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    GestureDetector(
                                      child: Container(
                                        height: 60,
                                        color: Colors.transparent,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                                          children: [
                                            GestureDetector(
                                              child: Row(
                                                children: [
                                                  Text(user?.account?.name ?? "",style: TextStyle(fontSize: 18,fontWeight: FontWeight.w600),),
                                                  // Image.asset("icon_edit.png".getAsset())
                                                ],
                                              ),
                                              onTap: (){
                                                // showEnterText(
                                                //     context,
                                                //     content: user.account?.name,
                                                //     autofocus: true,
                                                //     title: LanguageLocalizations.of(context).change_wallet_name,
                                                //     hintText: LanguageLocalizations.of(context).please_enter_wallet_name,
                                                //     onConfirm: (value) async {
                                                //       try{
                                                //         showLoading(context);
                                                //         await Api(context).userUpdate(user.account?.address, value, user.account?.avatar);
                                                //         user.account?.name = value;
                                                //         Provider.of<UserModel>(context!, listen: false).account = user.account;
                                                //         DBManager.saveAccount(user.account);
                                                //         Navigator.of(context).pop();
                                                //       }catch(e){
                                                //         Navigator.of(context!).pop();
                                                //       }
                                                //     }
                                                // );
                                              },
                                            ),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(TextUtils.simplifyAddress(user?.account?.getAddress()),style: Constant.subText,),
                                                Expanded(child: Container()),
                                                Image.asset("icon_arrow_drop_down.png".getAsset()),
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                      onTap: (){
                                        showSelectAccount(context,onSelect: (value) async {
                                          await DBManager.saveAccount(value);
                                          Provider.of<UserModel>(context, listen: false).account = value;
                                          WebSocketManager.login(context);
                                          DappService.reload();
                                        });
                                      },
                                    ),
                                    Container(height: 15,),
                                    if(user?.account?.type != "1")  Row(
                                      children: [
                                        GestureDetector(
                                          child: Image.asset("icon_qrcode.png".getAsset()),
                                          onTap: (){
                                            Navigator.of(context!).pushNamed("personal_qrcode");
                                          },
                                        ),
                                        Container(width: 10,),
                                        SubButton(null,
                                            height: 24,
                                            borderRadius: BorderRadius.circular(50),
                                            padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
                                            borderColor: ColorHolder.line,
                                            child: Row(
                                              children: [
                                                Image.asset("icon_account_setting.png".getAsset()),
                                                Container(width: 4,),
                                                Text(LanguageLocalizations.of(context).update_account_info,style: TextStyle(fontSize: 12),),
                                              ],
                                            ),
                                            onTap: () async {
                                              await Navigator.of(context).pushNamed("wallet_manage_detail",arguments: {"account":user?.account});
                                            }
                                        ),
                                        Container(width: 10,),
                                        if(user?.account?.backedUp != true) SubButton(null,
                                            height: 24,
                                            borderRadius: BorderRadius.circular(50),
                                            padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
                                            borderColor: ColorHolder.line,
                                            child: Row(
                                              children: [
                                                Image.asset("icon_warn_circle.png".getAsset()),
                                                Container(width: 4,),
                                                Text(LanguageLocalizations.of(context).no_back_up,style: TextStyle(fontSize: 12),),
                                              ],
                                            ),
                                            onTap: () async {
                                              // Navigator.of(context!).pushNamed("wallet_manage");
                                              await Navigator.of(context).pushNamed("wallet_manage_detail",arguments: {"account":user?.account});
                                            }
                                        ),
                                      ],
                                    )
                                  ],
                                )
                            )
                          ],
                        ),
                      ),

                      Line(height: 8),

                      TabItem(title: LanguageLocalizations.of(context).wallet_manage,icon: Image.asset("images/icon_setting_wallet.png",color: ColorHolder.icon), onTap: (){
                        Navigator.of(context!).pushNamed("wallet_manage");
                      }),

                      Line(height: 8),

                      TabItem(title: LanguageLocalizations.of(context).safe_setting,icon: Image.asset("images/icon_setting_safe.png",color: ColorHolder.icon), onTap: (){
                        Navigator.of(context!).pushNamed("use_setting");
                      }),


                      // TabItem(title: LanguageLocalizations.of(context).address_book,icon: Image.asset("images/icon_setting_address_book.png",), onTap: (){
                      //   Navigator.of(context!).pushNamed("address_book");
                      // }),

                      TabItem(title: LanguageLocalizations.of(context).language,icon: Image.asset("images/icon_setting_language.png",color: ColorHolder.icon), onTap: (){
                        showSelectLanguage(context, LanguageLocalizations.of(context).select_language, Global.languages, (value){
                          Provider.of<LocaleModel>(context!, listen: false).locale = value;
                          setState(() {});
                        });
                      }),

                      TabItem(title: LanguageLocalizations.of(context).invite_friend,icon: Image.asset("images/icon_setting_gift.png",color: ColorHolder.icon), onTap: (){
                        Navigator.of(context!).pushNamed("promotion_poster");
                      }),

                      TabItem(title: LanguageLocalizations.of(context).about_us,icon: Image.asset("images/icon_setting_agreement.png",color: ColorHolder.icon), onTap: (){
                        Navigator.of(context!).pushNamed("about_us");
                      }),

                      TabItem(title: LanguageLocalizations.of(context).feed_back,icon: Image.asset("images/icon_feed_back.png",color: ColorHolder.icon), onTap: (){
                        Navigator.of(context!).pushNamed("feedback");
                      }),
                      TabItem(
                        title: LanguageLocalizations.of(context).check_update,
                        showRedDot: appInfo != null && appInfo["versionNum"] > num.parse(Global.packageInfo!.buildNumber),
                        icon: Image.asset("images/icon_setting_upgrade.png",color: ColorHolder.icon),
                        onTap: (){
                          getAppVersion(click: true);
                        }
                      ),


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
        color: ColorHolder.icon,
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
    if(click == true){
      showLoading(context);
    }
    try{
      // if(appInfo == null){
        var result = await Api(context).appVersion(Platform.isIOS ? "ios" : "android");
        if(click == true){
          Navigator.of(context).pop();
        }
        setState(() {
          appInfo = result;
        });
      // }
      if(appInfo["versionNum"] <= num.parse(Global.packageInfo!.buildNumber)){
        if(click == true){
          showSuccess(context, LanguageLocalizations.of(context).already_last_version);
        }
        return;
      }else{
        if(click == true) {
          showSingleButtonDialog(context, appInfo["remark"] ,appInfo["versionCode"],title: LanguageLocalizations.of(context).find_new_version,confirm: LanguageLocalizations.of(context).immediate_updated,callback: (){
            if(Platform.isIOS){
              LaunchReview.launch(androidAppId: Global.packageInfo!.packageName, iOSAppId: Global.iOSAppId);
            }else{
              launch(appInfo["downUrl"]);
            }
          });
        }
      }
      // if(click == true){
      //   await LaunchReview.launch(androidAppId: Global.packageInfo!.packageName, iOSAppId: Global.iOSAppId);
      //   return;
      // }
      // // result["downloadUrl"] = "https://www.goodlucktrading.net/downloads/juuce/app-release.apk";
      //
      // if(click == true){
      //   await launch(appInfo["downUrl"]);
      // }

    }catch(e){
      if(click == true){
        Navigator.of(context).pop();
      }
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
