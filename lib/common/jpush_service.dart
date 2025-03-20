
import 'package:flutter/services.dart';
// import 'package:jpush_flutter/jpush_flutter.dart';

class JPushService{

  // final JPush jpush = new JPush();

  // Platform messages are asynchronous, so we initialize in an async method.
  // Future<void> initPlatformState() async {
  //   String? platformVersion;
  //
  //   try {
  //
  //     jpush.addEventHandler(
  //         onReceiveNotification: (Map<String, dynamic> message) async {
  //           print("JPushService onReceiveNotification: $message");
  //
  //         }, onOpenNotification: (Map<String, dynamic> message) async {
  //       print("JPushService onOpenNotification: $message");
  //
  //     }, onReceiveMessage: (Map<String, dynamic> message) async {
  //       print("JPushService onReceiveMessage: $message");
  //     }, onReceiveNotificationAuthorization:
  //         (Map<String, dynamic> message) async {
  //       print("JPushService onReceiveNotificationAuthorization: $message");
  //
  //     }, onNotifyMessageUnShow: (Map<String, dynamic> message) async {
  //       print("JPushService onNotifyMessageUnShow: $message");
  //
  //     }, onInAppMessageShow: (Map<String, dynamic> message) async {
  //       print("JPushService onInAppMessageShow: $message");
  //
  //     }, onInAppMessageClick: (Map<String, dynamic> message) async {
  //       print("JPushService onInAppMessageClick: $message");
  //
  //     }, onConnected: (Map<String, dynamic> message) async {
  //       print("JPushService onConnected: $message");
  //
  //     });
  //   } on PlatformException {
  //     platformVersion = 'JPushService Failed to get platform version.';
  //     print(platformVersion);
  //   }
  //
  //   jpush.setAuth(enable: true);
  //   jpush.setup(
  //     appKey: "6939dde5a9d50bf0f8f07a60", //你自己应用的 AppKey
  //     channel: "developer-default",
  //     production: false,
  //     debug: true,
  //   );
  //   jpush.applyPushAuthority(new NotificationSettingsIOS(sound: true, alert: true, badge: true));
  //
  //   // Platform messages may fail, so we use a try/catch PlatformException.
  //   jpush.getRegistrationID().then((rid) {
  //     print("JPushService get registration id : $rid");
  //
  //   });
  //
  //   // iOS要是使用应用内消息，请在页面进入离开的时候配置pageEnterTo 和  pageLeave 函数，参数为页面名。
  //   jpush.pageEnterTo("HomePage"); // 在离开页面的时候请调用 jpush.pageLeave("HomePage");
  //
  //
  // }


}