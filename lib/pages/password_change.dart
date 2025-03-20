import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:sprintf/sprintf.dart';
import 'package:uuid/uuid.dart';

import '../common/api.dart';
import '../common/db_manager.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../models/account.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';



class PasswordChangeScreen extends StatefulWidget {


  @override
  State createState() => new _PasswordChangeScreenState();

}

class _PasswordChangeScreenState extends State with WidgetsBindingObserver {



  FocusNode _blankNode = FocusNode();
  FocusNode _passwordNode = FocusNode();
  List<dynamic> notices = [];
  String? currentPassword;
  String? newPassword;
  String? newPasswordAgain;
  bool next = false;
  bool _checked = false;

  int errorCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: Appbar(
          title: LanguageLocalizations.of(context).change_password,
        ).init(context),
        backgroundColor: ColorStyle.pageBackgroundColor,
        resizeToAvoidBottomInset: false,
        body: GestureDetector(
          onTap: (){
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                RichText(
                  text: TextSpan(
                      style: TextStyle(fontFamily: Global.fontFamily,color: ColorHolder.text,fontSize: 12),
                      text: LanguageLocalizations.of(context).password_only_saved_locally1,
                      children: [
                        TextSpan(
                            text: LanguageLocalizations.of(context).password_only_saved_locally2,
                            style: TextStyle(color: ColorStyle.red)
                        ),
                      ]
                  ),
                ),

                Container(height: 30,),



                Container(
                  child: SmartTextField(
                    title: LanguageLocalizations.of(context).current_password,
                    hintText: LanguageLocalizations.of(context).enter_current_password,
                    obscureText: true,
                    onChanged: (value){
                      currentPassword = value;
                      checkNext();
                    },
                  ),
                ),

                Container(height: 20,),


                Container(
                  child: SmartTextField(
                    title: LanguageLocalizations.of(context).set_password,
                    hintText: LanguageLocalizations.of(context).set_new_password,
                    obscureText: true,
                    onChanged: (value){
                      newPassword = value;
                      checkNext();
                    },
                  ),
                ),

                Container(height: 20,),

                Container(
                  child: SmartTextField(
                    title: LanguageLocalizations.of(context).confirm_new_password,
                    hintText: LanguageLocalizations.of(context).set_new_password_again,
                    obscureText: true,
                    onChanged: (value){
                      newPasswordAgain = value;
                      checkNext();
                    },
                  ),
                ),


                Container(height: 30,),


                Container(
                  width: double.infinity,
                  height: 50,
                  child: MainButton(LanguageLocalizations.of(context).confirm,onTap:() async {
                    if(Global.profile.changePasswordErrorTime != null && DateTime.now().millisecondsSinceEpoch - Global.profile.changePasswordErrorTime! < 6000000){
                      showChangeCountMax();
                      return;
                    }
                    if(currentPassword != Global.profile.password){
                      errorCount++;
                      if(errorCount >= 3){
                        Global.profile.changePasswordErrorTime = DateTime.now().millisecondsSinceEpoch;
                        Global.saveProfile();
                        showChangeCountMax();
                        return;
                      }
                      showError(context, sprintf(LanguageLocalizations.of(context).password_error_count,["${3-errorCount}"]));
                      return;
                    }

                    if(TextUtils.isEmpty(newPassword)){
                      showError(context, LanguageLocalizations.of(context).enter_password_not_digits);
                      return;
                    }

                    if(newPassword!.length < 8){
                      showError(context, LanguageLocalizations.of(context).enter_password_not_digits);
                      return;
                    }

                    if(TextUtils.isEmpty(newPasswordAgain)){
                      showError(context, LanguageLocalizations.of(context).enter_password_not_digits);
                      return;
                    }

                    if(newPasswordAgain!.length < 8){
                      showError(context, LanguageLocalizations.of(context).enter_password_not_digits);
                      return;
                    }

                    if(newPassword != newPasswordAgain){
                      showError(context, LanguageLocalizations.of(context).passwords_not_match);
                      return;
                    }

                    List<Object?>? list = await DBManager.getConfig(DBManager.KEY_ACCOUNT);
                    if(list != null){
                      for (int i = 0;i<list.length;i++){
                        String element = list[i] as String;
                        Account account = Account.fromJson(jsonDecode(element));
                        print(jsonEncode(account));
                        account.decodeInfo();
                        account.password = newPassword;
                        account.encodeInfo();
                        account.getDecodeMnemonic();
                        account.getDecodePrivateKey();
                        await DBManager.saveAccount(account);
                        if(Global.profile.currentAccount?.getAddress() == account.getAddress()){
                          Global.profile.currentAccount = account;
                        }
                      }
                      if(!TextUtils.isEmpty(newPassword)){
                        Global.profile.password = newPassword;
                      }
                      Global.saveProfile();
                      showSuccess(context, LanguageLocalizations.of(context).change_success);
                      Future.delayed(Duration(milliseconds: 250),(){
                        Navigator.of(context).pop();
                      });
                    }
                  } ,borderRadius: BorderRadius.circular(50)),
                ),



              ],
            ),
            padding: EdgeInsets.all(15),
          ),
        )
    );

  }


  void showChangeCountMax(){
    var date = DateTime.fromMillisecondsSinceEpoch(Global.profile.changePasswordErrorTime!).add(Duration(hours: 2));
    var hour = date.difference(DateTime.now()).inHours;
    var minute = date.difference(DateTime.now()).inMinutes % 60;
    var text = "";
    if(hour > 0){
      text = text + " ${hour} " + LanguageLocalizations.of(context).hour;
    }
    if(minute > 0){
      text = text + " ${minute} " + LanguageLocalizations.of(context).minute;
    }
    showError(context, sprintf(LanguageLocalizations.of(context).password_error_count_max,[text]));
  }






  void checkNext(){
    next = !TextUtils.isEmpty(currentPassword) && !TextUtils.isEmpty(newPassword) && !TextUtils.isEmpty(newPasswordAgain) && _checked;
  }


  @override
  bool get wantKeepAlive => true;


}
