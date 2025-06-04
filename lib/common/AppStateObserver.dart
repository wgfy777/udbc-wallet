
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:flutter/widgets.dart';

import 'local_notification.dart';

class AppStateObserver extends WidgetsBindingObserver {

  static bool isInBackground = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
  super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      isInBackground = true;
      // 应用程序进入后台运行
      print("应用程序进入后台运行");
      // WebSocketManager.close();
      break;
      case AppLifecycleState.resumed:
      isInBackground = false;
      // 应用程序返回前台运行
      print("应用程序返回前台运行");
      Future.delayed(Duration(milliseconds: 500),(){
        if(Global.engagelabNotificationMessage != null){
          LocalNotification.handNotificationMessage(Global.engagelabNotificationMessage,context: Global.homeContext);
          Global.engagelabNotificationMessage = null;
        }
      });


      if(!WebSocketManager.isConnected()){
        WebSocketManager.login(getCurrentContext());
      }
      break;
      case AppLifecycleState.hidden:
        break;
    }
  }
}