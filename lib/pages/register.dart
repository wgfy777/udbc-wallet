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
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class RegisterScreen extends StatefulWidget {

  @override
  State createState() => new _RegisterScreenState();

}

class _RegisterScreenState extends State<RegisterScreen> with WidgetsBindingObserver {

  FocusNode _blankNode = FocusNode();

  String? loginName;
  String? password;
  String? password2;

  @override
  void initState() {
    super.initState();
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
        appBar: Appbar(
            title: "注册账户",
            showLeading: true,
        ).init(context),
        backgroundColor: ColorStyle.cardBackgroundColor,
        body: GestureDetector(
            onTap: () {
              FocusScope.of(context).requestFocus(_blankNode);
            },
            behavior: HitTestBehavior.translucent,
            child: SingleChildScrollView(
                child: Container(
                  padding: EdgeInsets.only(left: 15,right: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 40,),
                      Text("注册",style: TextStyle(color: ColorStyle.text,fontSize: 24,fontWeight: FontWeight.bold),),
                      SizedBox(height: 20,),
                      SmartTextField(
                        title: "账号",
                        hintText: "输入账号",
                        onChanged: (value){
                          loginName = value;
                        },
                      ),
                      SizedBox(height: 20,),
                      SmartTextField(
                        title: "密码",
                        hintText: "输入密码",
                        obscureText: true,
                        textInputType: TextInputType.visiblePassword,
                        onChanged: (value){
                          password = value;
                        },
                      ),
                      SizedBox(height: 20,),
                      SmartTextField(
                        title: "確認密码",
                        hintText: "請再次输入密码",
                        obscureText: true,
                        textInputType: TextInputType.visiblePassword,
                        onChanged: (value){
                          password2 = value;
                        },
                      ),
                      SizedBox(height: 40,),
                      MainButton("注册",borderRadius: BorderRadius.circular(50),height: 40,onTap: () async {
                        if(loginName == null || loginName?.isNotEmpty == false){
                          showInfo(context, "請輸入賬戶");
                          return;
                        }
                        if(password == null || password?.isNotEmpty == false){
                          showInfo(context, "請輸入密碼");
                          return;
                        }
                        if(password != password2){
                          showInfo(context, "兩次密碼輸入不一致");
                          return;
                        }
                        try{
                          showLoading(context);
                          await Api(context).v1UserRegist(loginName, password);
                          showSuccessTop(context, "提示", "註冊成功");
                          Navigator.of(context).pop();
                          Navigator.of(context).pop();
                        }catch(e){
                          Navigator.of(context!).pop();
                        }
                      }),
                    ],
                  ),
                )
            )
        )
    );

  }



}
