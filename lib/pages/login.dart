import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/bottom_sheet.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_button.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:flutter_jailbreak_detection/flutter_jailbreak_detection.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../common/style/common_style.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class LoginScreen extends StatefulWidget {

  @override
  State createState() => new _LoginScreenState();

}

class _LoginScreenState extends State<LoginScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  var textList = [];
  var subtextList = [];

  var currentLanguage;

  @override
  void initState() {
    super.initState();
    Global.languages.forEach((e){
      if(e["key"] == Global.profile.locale){
        currentLanguage = e["value"];
      }
    });
    Future.delayed(Duration(milliseconds: 100),(){
      checkSystem();
    });
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
//    FocusScope.of(context).requestFocus(FocusNode());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {

  }

  @override
  Widget build(BuildContext context) {
    if(textList.isEmpty){
      textList.add(LanguageLocalizations.of(context).login_text1);
      textList.add(LanguageLocalizations.of(context).login_text2);
      textList.add(LanguageLocalizations.of(context).login_text3);
      subtextList.add(LanguageLocalizations.of(context).login_sub_text1);
      subtextList.add(LanguageLocalizations.of(context).login_sub_text2);
      subtextList.add(LanguageLocalizations.of(context).login_sub_text3);
    }
    return new Scaffold(
        backgroundColor: ColorStyle.pageBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child:  Stack(
            children: [


              Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [

                        Image.asset("images/image_guide.png"),
                        Container(height: 20,),
                        Text(LanguageLocalizations.of(context).web3_only_enter,style: TextStyle(fontSize: 26,fontWeight: FontWeight.bold,fontFamily: "MiSansRegular"),textAlign: TextAlign.center,),
                        Container(height: 4,),
                        Text(LanguageLocalizations.of(context).wallet_transaction_nft,style: TextStyle(color: ColorHolder.subText,fontSize: 14),textAlign: TextAlign.center,),
                        Container(height: 10,),

                      ],
                    ),
                    height: 500,
                  ),

                  Container(height: 15,),

                  Container(
                    width: double.infinity,
                    height: 60,
                    margin: EdgeInsets.fromLTRB(15, 0, 15, 0),
                    child: MainButton(LanguageLocalizations.of(context).new_create_wallet, onTap: (){
                      Navigator.of(context).pushNamed("create_wallet");
                    },borderRadius: BorderRadius.circular(50)),
                  ),

                  Container(height: 15,),

                  Container(
                    width: double.infinity,
                    height: 60,
                    margin: EdgeInsets.fromLTRB(15, 0, 15, 0),
                    child: SubButton(LanguageLocalizations.of(context).import_wallet, onTap: (){
                      Navigator.of(context).pushNamed("import_wallet_first");
                    },borderRadius: BorderRadius.circular(50)),
                  ),

                  Container(height: 15,),

                ],
              ),


              Positioned(
                  right: 15,top: 60,
                  child: SmartButton(
                    child: Row(
                      children: [
                        Image.asset("icon_setting_language.png".getAsset()),
                        Container(width: 4,),
                        Text(currentLanguage ?? "",style: TextStyle(fontSize: 12),)
                      ],
                    ),
                    borderRadius: BorderRadius.circular(10),
                    side: WidgetStateProperty.all(BorderSide(color: ColorHolder.line),),
                    padding: EdgeInsets.fromLTRB(10, 0, 10, 0),
                    height: 36,
                    backgroundColor: ColorHolder.buttonWhite,
                    focusColor: ColorHolder.buttonWhiteOn,
                    onPressed: (){
                      showSelectLanguage(context, LanguageLocalizations.of(context).select_language, Global.languages, (value){
                        Provider.of<LocaleModel>(context, listen: false).locale = value;
                        Global.languages.forEach((e){
                          if(e["key"] == Global.profile.locale){
                            currentLanguage = e["value"];
                          }
                        });
                        setState(() {});
                      });
                    },
                  )
              ),
            ],
          ),
        )
    );

  }



  void checkSystem() async {
    bool jailbroken = await FlutterJailbreakDetection.jailbroken;
    if(jailbroken){
      showConfirmDialog(context, LanguageLocalizations.of(context).security_risks_present,
          hideCancel: true,
          title: LanguageLocalizations.of(context).roger,
          barrierDismissible: false,
          callback: (){
            SystemNavigator.pop();
          }
      );
    }
  }

}
