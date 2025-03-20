

import 'dart:convert';
import 'dart:io';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/models/session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../app.dart';
import '../i10n/localization_intl.dart';
import 'call_manager.dart';
import 'db_manager.dart';
import 'global.dart';

class LocalNotification{
  var flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  bool denial = false;
  static LocalNotification? instance;



  static const _notificationId = 888;


  Future<void> init({bool permissions = true}) async  {
    if(instance == null){
      instance = this;
      await _initNotification();
      if(permissions){
        await requestPermissions();
      }
    }
  }

  Future<void> requestPermissions() async {
    if (Platform.isIOS || Platform.isMacOS) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    } else if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
      flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImplementation?.requestNotificationsPermission();
    }
  }


  void showForeground(String? title,String? content) async{
    if(!Global.profile.notificationSwitch!){
      return;
    }
    flutterLocalNotificationsPlugin.show(
      _notificationId,
      title,
      content,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          Global.packageName,
          Global.appName,
          ongoing: true,
        ),
        iOS: DarwinNotificationDetails()
      ),
    );
  }

  void showNotification(String? title,String? content,String? payload) async{
    if(!Global.profile.notificationSwitch!){
      return;
    }
    var android = new AndroidNotificationDetails(
        Global.packageName, Global.appName,
        priority: Priority.max,importance: Importance.max,sound: RawResourceAndroidNotificationSound('message')
    );
    var iOS = new DarwinNotificationDetails(presentSound: true);
    var platform = new NotificationDetails(android: android,iOS: iOS);
    await flutterLocalNotificationsPlugin.show(
        _notificationId, title, content, platform,
        payload: payload);
  }


  void showNotificationData(dynamic message) async {
    if(!Global.profile.notificationSwitch!){
      return;
    }
    print("LocalPush showNotificationData");
    print(message);
    String title = '';
    var body;
    if (Platform.isIOS) {
      //{aps: {alert: {title: Tips, body: You have returned successfully.}}
      // final notification = message['aps']['alert'];
      title = message['title'];
      body = jsonDecode(message['body']);
    } else {
      //{notification: {title: Tips, body: You have rented successfully.}, data: {}}
      title = message['title'];
      body = jsonDecode(message['body']);
    }
    showNotification(title, body["content"],message['body']);
  }


  Future<void> _initNotification() async {
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_stat_message');
    final DarwinInitializationSettings initializationSettingsDarwin = DarwinInitializationSettings();
    final InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin);
    flutterLocalNotificationsPlugin.initialize(initializationSettings,onDidReceiveNotificationResponse:didReceiveLocalNotification,onDidReceiveBackgroundNotificationResponse:didReceiveLocalNotification);
  }

  @pragma('vm:entry-point')
  static void didReceiveLocalNotification(NotificationResponse notificationResponse) async {
    String? payload = notificationResponse.payload;
    var data = jsonDecode(payload!);
    switch(data["cmd"]){
      case 11:
        switch(data["chatType"]){
          case 2:
            print(data["extras"]["chatId"]);
            var session = await DBManager.getSessionByCurrentUser(data["extras"]["chatId"]);
            if(session != null){
              Navigator.pushNamedAndRemoveUntil(
                  navigatorKey.currentState!.overlay!.context,
                  'session',
                  ModalRoute.withName('/'),arguments:  {"session":session}
              );
            }
            // if(Global.isCalling != true){
            //
            //   if(data["extras"]["sessionId"] != null){
            //     if(data["extras"]["callType"] == 1){
            //       CallManager.openVoiceCall(getCurrentContext(),arguments: {"session":session,"invite":false,"sessionId":data["extras"]["sessionId"]});
            //     }else{
            //       CallManager.openVideoCall(getCurrentContext(),arguments: {"session":session,"invite":false,"sessionId":data["extras"]["sessionId"]});
            //     }
            //   }
            // }

            break;
          case 1:
            break;
        }
        break;
      default:
        Navigator.pushNamedAndRemoveUntil(navigatorKey.currentState!.overlay!.context,"home", (route) => route == null);
        break;
    }
  }

  static void handNotificationMessage(String? message,{BuildContext? context}) async {
    if(TextUtils.isEmpty(message)){
      return;
    }
    var data = jsonDecode(message!);
    switch(data["cmd"]){
      case 11:
        switch(data["chatType"]){
          case 2:
            var session = await DBManager.getSessionByCurrentUser(data["extras"]["chatId"]);
            if(session != null){
              if(data["extras"]["msgType"] == 19){
                if(Global.isCalling != true){
                  CallManager.openVoiceCall(context ?? getCurrentContext(),arguments: {"session":session,"invite":false,"sessionId":data["extras"]["sessionId"]});
                }
              }else if(data["extras"]["msgType"] == 20){
                if(Global.isCalling != true){
                  CallManager.openVideoCall(context ?? getCurrentContext(),arguments: {"session":session,"invite":false,"sessionId":data["extras"]["sessionId"]});
                }
              }else{
                Navigator.pushNamedAndRemoveUntil(
                    navigatorKey.currentState!.overlay!.context,
                    'session',
                    ModalRoute.withName('/'),arguments:  {"session":session}
                );
              }
            }

            break;
          case 1:
            break;
        }
        break;
      default:
        Navigator.pushNamedAndRemoveUntil(navigatorKey.currentState!.overlay!.context,"home", (route) => route == null);
        break;
    }
  }

}