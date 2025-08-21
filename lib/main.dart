import 'dart:convert';
import 'dart:io';

// import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'app.dart';
import 'common/AppStateObserver.dart';
import 'common/global.dart';

class EnvironmentConfig {
  static const APP_CHANNEL = String.fromEnvironment('APP_CHANNEL');
}

main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var appStateObserver = AppStateObserver();
  WidgetsBinding.instance.addObserver(appStateObserver);
  FlutterError.onError = (FlutterErrorDetails details) async {
    //线上环境，将异常交给zone统一处理
    if (Global.isRelease) {
    } else {
      //开发期间，走Console抛出
      FlutterError.dumpErrorToConsole(details);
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

