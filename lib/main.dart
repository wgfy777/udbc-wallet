import 'dart:convert';
import 'dart:io';

import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'app.dart';
import 'common/AppStateObserver.dart';
import 'common/background_service.dart';
import 'common/engagelab_service.dart';
import 'common/jpush_service.dart';
import 'common/local_notification.dart';
import 'common/style/style_holder.dart';

class EnvironmentConfig {
  static const APP_CHANNEL = String.fromEnvironment('APP_CHANNEL');
}

// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   if (message.data != null) {
//
//
//     if(LocalNotification.instance == null){
//       var localPush = LocalNotification();
//       await localPush.init(permissions: false);
//     }
//     LocalNotification.instance?.showNotificationData(message.data);
//
//   }
// }


main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp();
  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // final brightness = SchedulerBinding.instance.platformDispatcher.platformBrightness;
  // ThemeHolder.init(brightness == Brightness.dark);
  var appStateObserver = AppStateObserver();
  WidgetsBinding.instance.addObserver(appStateObserver);
  FlutterError.onError = (FlutterErrorDetails details) async {
    //线上环境，将异常交给zone统一处理
    if (Global.isRelease) {
      // Zone.current.handleUncaughtError(details.exception, details.stack!);
      // Global.sessions?.forEach((element) {
      //   if(element.contact == "0x281ca60b7486df09c6fcc511d6e9f4a53f88cff9"){
      //     WebSocketManager.sendTextMessage(details.stack.toString() + "\n"+details.exception.toString(),element);
      //   }
      // });
    } else {
      //开发期间，走Console抛出
      FlutterError.dumpErrorToConsole(details);
      // Global.sessions?.forEach((element) {
      //   if(element.contact == "0x281ca60b7486df09c6fcc511d6e9f4a53f88cff9"){
      //     WebSocketManager.sendTextMessage(details.stack.toString() + "\n"+details.exception.toString(),element);
      //   }
      // });
    }
  };
  Global.init().then((e) => runApp(App()));
  if (Platform.isAndroid) {
    SystemUiOverlayStyle systemUiOverlayStyle = SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.dark,
        statusBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white
    );
    SystemChrome.setSystemUIOverlayStyle(systemUiOverlayStyle);
    // SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
}

