import 'dart:convert';
import 'dart:io';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/web3_wallet.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:FlutterProject/states/profile_change_notifier.dart';
import 'package:FlutterProject/widgets/push/app_push.dart';
import 'package:FlutterProject/widgets/push/app_push.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../common/local_notification.dart';
import '../../common/text.dart';


class FirebasePush extends AppPush{

  // FirebaseMessaging? _firebaseMessaging ;
  // static FirebasePush? instance;
  //
  // @override
  // void init() {
  //   if(instance == null){
  //     // super.init();
  //     initFirebase();
  //     instance = this;
  //   }
  // }
  //
  // void initFirebase() async{
  //   await Firebase.initializeApp();
  //   _firebaseMessaging = FirebaseMessaging.instance;
  //   _firebaseMessaging?.getInitialMessage().then((RemoteMessage? message) => {
  //     if (message != null) {
  //       showNotificationData(message.data)
  //     }
  //   });
  //   FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //     print("onMessage");
  //     // var data = {};
  //     // data["title"] = message.notification?.title;
  //     // data["body"] = jsonDecode(message.notification!.body!);
  //     // var msg = {};
  //     // msg["notification"] = data;
  //     // msg["aps"] = {};
  //     // msg["aps"]["alert"] = data;
  //     showNotificationData(message.data);
  //   });
  //
  //   // FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  //   //   print("onMessageOpenedApp");
  //   //   showNotificationData(message.data);
  //   // });
  //
  //
  //   _firebaseMessaging?.requestPermission(sound: true, badge: true, alert: true);
  //   _firebaseMessaging?.getToken().then((token) {
  //     print("firebaseToken");
  //     print(token);
  //     Global.firebaseToken = token;
  //     try {
  //       if(Global.profile.currentAccount?.type != "1"){
  //         if(!TextUtils.isEmpty(Global.profile.currentAccount?.address)){
  //           Api().userAddToken(Global.profile.currentAccount?.address,token);
  //         }
  //       }
  //     } catch (ex) {
  //       print(ex?.toString());
  //     }
  //   }).catchError((err) {
  //     print(err?.message);
  //   });
  // }
  //
  // void showNotificationData(dynamic message) async {
  //   if(!Global.profile.notificationSwitch!){
  //     return;
  //   }
  //   print("FirebasePush showNotificationData");
  //   print(message);
  //   String title = '';
  //   var body;
  //   if(message["n_title"] != null && message['title'] == null){
  //     message['title'] = message['n_title'];
  //   }
  //   if(message["n_content"] != null && message['body'] == null){
  //     message['body'] = message['n_content'];
  //   }
  //   if (Platform.isIOS) {
  //     //{aps: {alert: {title: Tips, body: You have returned successfully.}}
  //     // final notification = message['aps']['alert'];
  //     // title = notification['title'];
  //     // body = notification['body'];
  //     title = message['title'];
  //     body = jsonDecode(message['body']);
  //   } else {
  //     //{notification: {title: Tips, body: You have rented successfully.}, data: {}}
  //     // final notification = message['notification'];
  //     title = message['title'];
  //     body = jsonDecode(message['body']);
  //   }
  //   // var msg = await WebSocketManager.handMessage(content,notification: false,responseServer: false);
  //   // var data = content["content"];
  //   print(body);
  //   LocalNotification.instance?.showNotificationData(message);
  //   // showNotification(title, body["content"],message['body']);
  // }

}