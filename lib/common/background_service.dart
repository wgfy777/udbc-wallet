
import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:FlutterProject/common/local_notification.dart';
import 'package:flutter/cupertino.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BackgroundService {



  static const  notificationId = 888;



  static Future<void> initializeService() async {
    // final service = FlutterBackgroundService();
    //
    // await service.configure(
    //     androidConfiguration: AndroidConfiguration(
    //     onStart: onStart,
    //     autoStart: false,
    //     isForegroundMode: true,
    //     notificationChannelId: notificationChannelId, // this must match with notification channel you created above.
    //     initialNotificationTitle: 'AET HD',
    //     initialNotificationContent: 'Background Service.',
    //     foregroundServiceNotificationId: notificationId,
    //   ),
    //   iosConfiguration: IosConfiguration(
    //     autoStart: true,
    //     onBackground: onIosBackground,
    //     onForeground: onStart,
    //   )
    // );

  }

  // @pragma('vm:entry-point')
  // static Future<bool> onIosBackground(ServiceInstance service) async {
  //   WidgetsFlutterBinding.ensureInitialized();
  //   DartPluginRegistrant.ensureInitialized();
  //   SharedPreferences preferences = await SharedPreferences.getInstance();
  //   await preferences.reload();
  //   final log = preferences.getStringList('log') ?? <String>[];
  //   log.add(DateTime.now().toIso8601String());
  //   await preferences.setStringList('log', log);
  //   return true;
  // }

  // @pragma('vm:entry-point')
  // static Future<void> onStart(ServiceInstance service) async {
  //   DartPluginRegistrant.ensureInitialized();
  //   if (service is AndroidServiceInstance) {
  //     service.on('setAsForeground').listen((event) {
  //       service.setAsForegroundService();
  //     });
  //
  //     service.on('setAsBackground').listen((event) {
  //       service.setAsBackgroundService();
  //     });
  //   }
  //   service.on('stopService').listen((event) {
  //     service.stopSelf();
  //   });
  //   Timer.periodic(const Duration(seconds: 1), (timer) async {
  //     if (service is AndroidServiceInstance) {
  //       if (await service.isForegroundService()) {
  //         LocalNotification.instance?.showForeground("AET HD", "Background Service.");
  //         // if you don't using custom notification, uncomment this
  //         // service.setForegroundNotificationInfo(
  //         //   title: "AET HD",
  //         //   content: "Background Service.",
  //         // );
  //       }
  //     }
  //   });
  // }


}