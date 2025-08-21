import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';


import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../app.dart';
import '../common/api.dart';
import '../common/func.dart';
import '../common/global.dart';
import '../common/style/common_style.dart';
import '../common/widget.dart';
import '../i10n/localization_intl.dart';
import '../states/profile_change_notifier.dart';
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
  String? loginName;
  String? password;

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
    return new Scaffold(
        backgroundColor: ColorStyle.cardBackgroundColor,
        body: GestureDetector(
          onTap: () {
            FocusScope.of(context).requestFocus(_blankNode);
          },
          behavior: HitTestBehavior.translucent,
          child: SafeArea(child: SingleChildScrollView(
              child: Container(
                padding: EdgeInsets.only(left: 15,right: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 80,),
                    Text("登录",style: TextStyle(color: ColorStyle.text,fontSize: 24,fontWeight: FontWeight.bold),),
                    SizedBox(height: 40,),
                    SmartTextField(
                      title: "账号",
                      hintText: "输入账号",
                      onChanged: (value){
                        loginName = value;
                      },
                    ),
                    SizedBox(height: 40,),
                    SmartTextField(
                      title: "密码",
                      hintText: "输入密码",
                      obscureText: true,
                      textInputType: TextInputType.visiblePassword,
                      onChanged: (value){
                        password = value;
                      },
                    ),
                    SizedBox(height: 40,),
                    MainButton("登录",borderRadius: BorderRadius.circular(50),height: 40,onTap: () async {
                      if(loginName == null || loginName?.isNotEmpty == false){
                        showInfo(context, "請輸入賬戶");
                        return;
                      }
                      if(password == null || password?.isNotEmpty == false){
                        showInfo(context, "請輸入密碼");
                        return;
                      }
                      try{
                        showLoading(context);
                        var result = await Api(context).v1UserLogin(loginName, password);
                        Global.profile.token = result["token"];
                        Global.saveProfile();
                        Navigator.of(context).pop();
                        showSuccessTop(context, "提示", "登录成功");
                        Navigator.pushNamedAndRemoveUntil(navigatorKey.currentState!.overlay!.context,"home", (route) => route == null);
                      }catch(e){
                        Navigator.of(context!).pop();
                      }
                    }),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(onPressed: (){
                          Navigator.of(context!).pushNamed("register");
                        }, child: Text("註冊賬戶",style: TextStyle(color: ColorStyle.themeColor),))
                      ],
                    ),
                  ],
                ),
              )
          ),)
        )
    );

  }



  // root提示
  void checkSystem() async {
    // bool jailbroken = await FlutterJailbreakDetection.jailbroken;
    // if(jailbroken){
    //   showConfirmDialog(context, LanguageLocalizations.of(context).security_risks_present,
    //       hideCancel: true,
    //       title: LanguageLocalizations.of(context).roger,
    //       barrierDismissible: false,
    //       callback: (){
    //         SystemNavigator.pop();
    //       }
    //   );
    // }
  }

}
