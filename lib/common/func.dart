import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:developer' as Developer;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:convert/convert.dart';
import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:ezwalletflutter/common/style/common_style.dart';
import 'package:ezwalletflutter/common/text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
// import 'package:scan/scan.dart';

import '../app.dart';
import '../i10n/localization_intl.dart';
import '../widgets/smart_button.dart';
import 'api.dart';

import 'global.dart';


String MD5(data){
  var content = Utf8Encoder().convert(data);
  var digest = md5.convert(content);
  return digest.toString();
}

void showLoading(context, {String? text}) {
  text = text ?? LanguageLocalizations.of(context)?.loading;
  showDialog(
    barrierDismissible: false,
    context: context,
    builder: (context) {
      return Center(
        child: Container(
          decoration: BoxDecoration(
              color: ColorStyle.cardBackgroundColor,
              borderRadius: BorderRadius.circular(3.0),
              boxShadow: [
                //阴影
                BoxShadow(
                  color: Colors.black12,
                  //offset: Offset(2.0,2.0),
                  blurRadius: 10.0,
                )
              ]),
          padding: EdgeInsets.all(16),
          margin: EdgeInsets.all(16),
          constraints: BoxConstraints(minHeight: 120, minWidth: 180),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                height: 30,
                width: 30,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: ColorStyle.icon,
                ),
              ),
            ],
          ),
        ),
      );
    }
  );
}

showInfo(context, String text) {
  Fluttertoast.showToast(
      msg: text,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.CENTER,
      timeInSecForIosWeb: 1,
      backgroundColor: ColorStyle.themeColor,
      textColor: Colors.white,
      fontSize: 16.0
  );
}

showSuccess(context, String? text) {
  if (text == null) {
    text = LanguageLocalizations.of(context)?.successful_operation;
  }
  FToast().init(context).showToast(
      gravity: ToastGravity.CENTER,
      toastDuration: Duration(seconds: 2),
      child: Container(
        padding: EdgeInsets.fromLTRB(30, 15, 30, 15),
        decoration: BoxDecoration(
          color: ColorStyle.cardBackgroundColor,
          borderRadius: BorderRadius.circular(5),
          boxShadow: [
            BoxShadow(
              color: ColorStyle.black.withAlpha(100),
              offset: Offset(0, 0),
              blurRadius: 10,
              spreadRadius: 5,
            ),
          ],
        ),
        margin: EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(5),
              margin: EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: ColorStyle.themeColor,width: 1)
              ),
              child: Icon(Icons.done,color: ColorStyle.themeColor,size: 20,),
            ),
            Text(text??"",style: TextStyle(color: ColorStyle.themeColor,fontFamily: Global.fontFamily),)
          ],
        ),
      )
  );
  // Fluttertoast.showToast(
  //     msg: text,
  //     toastLength: Toast.LENGTH_SHORT,
  //     gravity: ToastGravity.CENTER,
  //     timeInSecForIosWeb: 1,
  //     backgroundColor: ColorStyle.themeColor,
  //     textColor: Colors.white,
  //     fontSize: 16.0
  // );
}


showSuccessTop(context, String? title,String? text) {
  if (text == null) {
    text = LanguageLocalizations.of(context)?.successful_operation;
  }
  FToast().init(context).showToast(
      gravity: ToastGravity.TOP,
      toastDuration: Duration(seconds: 2),
      child: Container(
        padding: EdgeInsets.fromLTRB(15, 15, 15, 15),
        decoration: BoxDecoration(
          color: ColorStyle.cardBackgroundColor,
          borderRadius: BorderRadius.circular(5),
          boxShadow: [
            BoxShadow(
              color: ColorStyle.black.withAlpha(50),
              offset: Offset(0, 0),
              blurRadius: 10,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(2),
                  margin: EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      color: ColorStyle.cyan
                  ),
                  child: Icon(Icons.done,color: Colors.white,size: 12,),
                ),
                Text(title??"",style: TextStyle(color: ColorStyle.text,fontWeight: FontWeight.bold,fontFamily: Global.fontFamily),)
              ],
            ),
            Container(height: 10,),
            Text(text??"",style: TextStyle(color: ColorStyle.text,fontFamily: Global.fontFamily),)
          ],
        ),
      )
  );
}

Future<dynamic> toScanImage(BuildContext context,String? imagePath,{bool autoCheck = true}) async {
  // if(TextUtils.isEmpty(imagePath))return null;
  // var result = await Scan.parse(imagePath!);
  // if(autoCheck){
  //   checkText(context, result);
  // }else{
  //   return result;
  // }
}

Future<bool?> showConfirmDialog(context, String content, {Function? callback, Function? cancelCallback, String? confirm, String? cancel, String? title, Widget? icon,bool hideCancel = false,Widget? customView,bool barrierDismissible = true}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) {
      return AlertDialog(
        contentPadding: EdgeInsets.all(0),
        backgroundColor: ColorStyle.cardBackgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        content: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if(icon != null) Container(
                child: icon,
                margin: EdgeInsets.only(top: 15),
              ),
              Container(
                margin: EdgeInsets.all(15),
                child: Text(title != null ? title : LanguageLocalizations.of(context)!.tips,style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold,color: ColorStyle.text,fontFamily: Global.fontFamily),),
              ),
              Container(
                margin: EdgeInsets.fromLTRB(15, 0, 15, 0),
                child: Text(content,style: TextStyle(fontSize: 15,color: ColorStyle.text,fontFamily: Global.fontFamily),),
              ),
              if(customView != null) Container(child: customView,padding: EdgeInsets.only(left: 15,right: 15,bottom: 10,top: 10),),
              Container(height: 15,),
              Container(width: double.infinity,height: 1,color: ColorStyle.line,),
              ClipRRect(
                borderRadius: BorderRadius.only(bottomRight: Radius.circular(5),bottomLeft: Radius.circular(5)),
                child: Row(
                  children: [
                    if(hideCancel == false)Expanded(
                        child: SmartButton(
                          text: cancel ?? LanguageLocalizations.of(context)!.cancel,
                          onPressed: (){
                            Navigator.of(context).pop(true);
                            if (cancelCallback != null) {
                              cancelCallback();
                            }
                          },
                        )
                    ),
                    if(hideCancel == false)Container(
                      height: 50,
                      width: 1,
                      color: ColorStyle.line,
                    ),
                    Expanded(
                        child: SmartButton(
                          text: confirm ?? LanguageLocalizations.of(context)!.confirm,
                          onPressed: (){
                            Navigator.of(context).pop(true);
                            if (callback != null) {
                              callback();
                            }
                          },
                        )
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      );
    },
  );
}

showError(context, String? text) {
  if(context == null){
    context = getCurrentContext();
  }
  if (text == null) {
    text = LanguageLocalizations.of(context)?.failed_operation;
  }
  FToast().init(context).showToast(
      gravity: ToastGravity.CENTER,
      toastDuration: Duration(seconds: 2),
      child: Container(
        padding: EdgeInsets.fromLTRB(30, 15, 30, 15),
        decoration: BoxDecoration(
            color: ColorStyle.cardBackgroundColor,
            borderRadius: BorderRadius.circular(5),
            boxShadow: [
              BoxShadow(
                color: ColorStyle.black.withAlpha(100),
                offset: Offset(0, 0),
                blurRadius: 10,
                spreadRadius: 5,
              ),
            ],
        ),
        margin: EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(5),
              margin: EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: ColorStyle.text,width: 1)
              ),
              child: Icon(Icons.priority_high,color: ColorStyle.text,size: 20,),
            ),
            Text(text??"",style: TextStyle(color: ColorStyle.text,fontSize: 16,fontFamily: Global.fontFamily),)
          ],
        ),
      )
  );
}

showErrorLong(context, String? text) {
  if (text == null) {
    text = LanguageLocalizations.of(context)?.failed_operation;
  }
  FToast().init(context).showToast(
      gravity: ToastGravity.CENTER,
      toastDuration: Duration(seconds: 5),
      child: Container(
        padding: EdgeInsets.fromLTRB(30, 15, 30, 15),
        decoration: BoxDecoration(
            color: ColorStyle.cardBackgroundColor,
            borderRadius: BorderRadius.circular(5),
            boxShadow: [
              BoxShadow(
                color: ColorStyle.black.withAlpha(100),
                offset: Offset(0, 0),
                blurRadius: 10,
                spreadRadius: 5,
              ),
            ],
        ),
        margin: EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(5),
              margin: EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50),
                  border: Border.all(color: ColorStyle.text,width: 1)
              ),
              child: Icon(Icons.priority_high,color: ColorStyle.text,size: 20,),
            ),
            Text(text??"",style: TextStyle(color: ColorStyle.text,fontSize: 16),)
          ],
        ),
      )
  );
}


Future<dynamic> toScanQRCode(BuildContext context) async {
  var result = await Navigator.of(context).pushNamed("scan");
  checkText(context, result);
}

// Future<dynamic> toScanImage(BuildContext context,String? imagePath,{bool autoCheck = true}) async {
//   if(TextUtils.isEmpty(imagePath))return null;
//   var result = await Scan.parse(imagePath!);
//   if(autoCheck){
//     checkText(context, result);
//   }else{
//     return result;
//   }
// }

Future<dynamic> checkText(BuildContext context,dynamic text) async {
  if(text != null){
    String resultStr = text.toString();
  }
}

void logPrint(dynamic message){
  if(!Global.isRelease){
    Developer.log("$message");
  }
}

void copyText(BuildContext context,String? text){
  if(TextUtils.isEmpty(text)){
    showSuccess(context, LanguageLocalizations.of(context).copy_failed);
    return;
  }
  Clipboard.setData(ClipboardData(text:text!));
  showSuccess(context, LanguageLocalizations.of(context).copy_success);
}

String simplifyTokenAmount(String? amount){
    amount = num.parse(amount ?? "0").toStringAsFixed(7);
    return Decimal.parse(amount.substring(0,amount.length-1)).toString();
}

String timestampToYMDHMS(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("yyyy-MM-dd HH:mm:ss").format(time);
}

String timestampToYMDHM(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("yyyy-MM-dd HH:mm").format(time);
}

String timestampToYMD(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("yyyy-MM-dd").format(time);
}


String timestampToMD(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("MM-dd").format(time);
}


String timestampToHMMD(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("HH:mm MM/dd").format(time);
}
String timestampToMMddHHmm(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("MM-dd HH:mm").format(time);
}
String timestampToHM(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("HH:mm").format(time);
}

String timestampToHMS(int timestamp){
  var time = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return DateFormat("HH:MM:SS").format(time);
}

String reckonTimestampToHMS(int time) {

    int countTime = time ~/ 1000;

    int hour = (countTime ~/ 3600) % 24;
    int minute = countTime % 3600 ~/60;
    int second = countTime % 60;

    var str = '';
    if (hour > 0) {
      str = str + hour.toString()+':';
    }

    if (minute / 10 < 1) {
      str = str + '0' + minute.toString() + ":";
    } else {
      str = str + minute.toString() + ":";
    }

    if (second / 10 < 1) {
      str = str + '0' + second.toString();
    } else {
      str = str + second.toString();
    }

    return str;

}

String getSizeString({int bytes = 0, int decimals = 0}) {
  if(bytes == 0){
    return "0B";
  }
  const suffixes = ["B", "KB", "MB", "GB", "TB"];
  var i = (log(bytes) / log(1024)).floor();
  return ((bytes / pow(1024, i)).toStringAsFixed(decimals)) + suffixes[i];
}

String? substringText(String? text,{int length = 10}){
  if(text == null || text.length <= length){
    return text;
  }
  var t = text.substring(text.length - length,text.length);
  return "..."+t;
}
String formatTokenBalance(BigInt balance, int precision) {
  // 获取 10^precision
  BigInt divisor = BigInt.from(10).pow(precision);

  // 使用整数运算保留指定精度的小数部分
  BigInt wholePart = balance ~/ divisor; // 获取整数部分
  BigInt fractionalPart = balance % divisor; // 获取余数部分

  // 转换余数部分为小数
  String fractionalString = fractionalPart.toString().padLeft(precision, '0');

  // 组装结果
  String formattedBalance = '$wholePart.$fractionalString';

  // 返回格式化后的余额
  return formattedBalance;
}

BuildContext getCurrentContext(){
  return navigatorKey.currentState!.overlay!.context;
}


Future<bool> isNetworking() async {
  final connectivityResult = await (Connectivity().checkConnectivity());
  return connectivityResult != ConnectivityResult.none;
  return true;
}

String? subString(String? text,int length){
  if(TextUtils.isEmpty(text)){
    return null;
  }
  if(text!.length > length){
    return text.substring(0,length)+"...";
  }
  return text;
}



