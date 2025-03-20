import 'dart:convert';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../app.dart';
import '../../i10n/localization_intl.dart';


abstract class AppPush{

  var flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  void init(){
    _initNotification();
  }

  void showNotification(String title,String content,String payload) async{


    var android = new AndroidNotificationDetails(
        Global.packageName, Global.appName,
        priority: Priority.max,importance: Importance.max,sound: RawResourceAndroidNotificationSound('message')
    );
    var iOS = new DarwinNotificationDetails(presentSound: true);
    var platform = new NotificationDetails(android: android,iOS: iOS);
    await flutterLocalNotificationsPlugin.show(
        0, title, content, platform,
        payload: payload);
  }

  void _initNotification() async {
    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_stat_message');
    final DarwinInitializationSettings initializationSettingsDarwin = DarwinInitializationSettings();
    final InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin);
    flutterLocalNotificationsPlugin.initialize(initializationSettings,onDidReceiveNotificationResponse:  (NotificationResponse notificationResponse) {
      didReceiveLocalNotification(notificationResponse.payload);
    },onDidReceiveBackgroundNotificationResponse: (NotificationResponse notificationResponse){
      didReceiveLocalNotification(notificationResponse.payload);
    });
  }

  Future onDidReceiveLocalNotification(int id, String? title, String? body, String? payload) async {
    switch(payload){
      case "home":
        // await Navigator.of().pushNamedAndRemoveUntil("home", (route) => route == null);
        break;
      default:
        // await Navigator.pushNamed(null,"home");
        break;
    }
  }

  Future didReceiveLocalNotification(String? payload) async {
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
            break;
          case 1:
            break;
        }
        break;
    }
  }


}