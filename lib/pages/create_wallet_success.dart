import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/style/style_holder.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../common/style/common_style.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';


class CreateWalletSuccessScreen extends StatefulWidget {

  @override
  State createState() => new _CreateWalletSuccessScreenState();

}

class _CreateWalletSuccessScreenState extends State<CreateWalletSuccessScreen> with WidgetsBindingObserver {

  // final WebViewController controller = WebViewController()
  //   ..setJavaScriptMode(JavaScriptMode.unrestricted)
  //   ..setBackgroundColor(const Color(0x00000000))
  //   ..setNavigationDelegate(
  //     NavigationDelegate(
  //       onProgress: (int progress) {
  //         // 页面加载进度变化时会调用
  //       },
  //       onPageStarted: (String url) {
  //         // 页面开始加载时调用
  //       },
  //       onPageFinished: (String url) {
  //         // 页面加载完成时调用
  //       },
  //       onWebResourceError: (WebResourceError error) {
  //         // 页面加载出错时调用
  //       },
  //     ),
  //   )
  //   ..loadRequest(Uri.parse('https://my.spline.design/toyrocketcopy-1397b38835640f4f974ab2698ea93773/'));

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          systemNavigationBarDividerColor: ColorStyle.tbRed,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: ColorStyle.tbRed,
          statusBarIconBrightness: Brightness.dark,
        )
    );
  }


  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }


  @override
  Widget build(BuildContext context) {


    return new Scaffold(
        backgroundColor: ColorStyle.tbRed,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          padding: EdgeInsets.all(Constant.pagePadding),
          decoration: BoxDecoration(
            color: ColorStyle.tbRed
            // gradient: RadialGradient(
            //     center: Alignment(-0.0, -0.4),
            //     colors: [
            //       ColorHolder.themeLight,
            //       ColorHolder.theme,
            //     ]),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              Expanded(child: Image.asset("images/img_safe.png")),
              // Expanded(
              //   child: WebViewWidget(
              //     controller: controller,
              //   ),
              // ),

              // Container(height: 100,),
              Text(LanguageLocalizations.of(context).can_use_wallet,style: TextStyle(color: ColorStyle.white,fontSize: 24,fontWeight: FontWeight.w600),),
              Container(height: 10,),
              Text(LanguageLocalizations.of(context).successfully_protected_your_wallet,style: TextStyle(color: ColorStyle.white),textAlign: TextAlign.center,),
              Container(height: 100,),
              Container(
                height: 50,
                child: CupertinoButton(
                    color: ColorStyle.white,
                    disabledColor: ColorStyle.lineColor,
                    borderRadius: BorderRadius.circular(50),
                    child: Text(LanguageLocalizations.of(context).start_use_app,style: TextStyle(color: ColorStyle.black),),
                    onPressed: () {
                      Navigator.of(context).pushNamedAndRemoveUntil("home", ModalRoute.withName('/'));
                    }
                ),
              ),
              Container(height: 100,),


            ],
          ),
        ),
    );

  }




}
