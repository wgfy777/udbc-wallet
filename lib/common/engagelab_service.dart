
import 'dart:convert';
import 'dart:io';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/message_manager.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_plugin_engagelab/flutter_plugin_engagelab.dart';
import 'package:uuid/uuid.dart';
import 'api.dart';
import 'global.dart';
import 'local_notification.dart' as LN;

class EngagelabService{

  String _platformVersion = 'Unknown';
  String _event_name = 'Unknown';
  String _event_data = 'Unknown';

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initPlatformState() async {

    FlutterPluginEngagelab.addEventHandler(
        onMTCommonReceiver: (Map<String, dynamic> message) async {
          FlutterPluginEngagelab.printMy("EngagelabService onMTCommonReceiver: $message");
          String event_name = message["event_name"];
          String event_data = message["event_data"];

          if(event_name == "onCustomMessage"){
            var data = {};
            data["title"] = jsonDecode(event_data)["title"];
            data["body"] = jsonDecode(event_data)["content"];
            if(LN.LocalNotification.instance == null){
              var localPush = LN.LocalNotification();
              await localPush.init();
            }
            if(data["body"]!=null){
              LN.LocalNotification.instance?.showNotificationData(data);
            }
          }

          if(event_name == "onNotificationClicked" || event_name == "didReceiveNotificationResponse"){
            var data = {};
            data["title"] = jsonDecode(event_data)["title"];
            data["body"] = jsonDecode(event_data)["extras"]["content"];
            if(LN.LocalNotification.instance == null){
              var localPush = LN.LocalNotification();
              await localPush.init();
            }
            if(data["body"]!=null){
              print("onNotificationClicked");
              print(data["body"]);
              Global.engagelabNotificationMessage = data["body"];
              // Future.delayed(Duration(milliseconds: Global.packageInfo == null ? 3000 : 1000),(){
              //   LN.LocalNotification.handNotificationMessage(data["body"]);
              // });
            }
          }


          if (Comparable.compare(event_name, "onConnectStatus") == 0 ||
              Comparable.compare(event_name, "networkDidLogin") == 0) {
              getRegistrationId();
          }


        });

    FlutterPluginEngagelab.configDebugMode(true);
    FlutterPluginEngagelab.setSiteName("Singapore");
    if (Platform.isIOS) {
      FlutterPluginEngagelab.initIos(
        appKey: Global.engagelabKey,
        channel: Global.engagelabChannle,
      );
      FlutterPluginEngagelab.checkNotificationAuthorizationIos();
    } else if (Platform.isAndroid) {
      FlutterPluginEngagelab.initAndroid();
    }
    // Platform messages may fail, so we use a try/catch PlatformException.
    // We also handle the message potentially returning null.
    getRegistrationId();
  }


  void getRegistrationId(){
    FlutterPluginEngagelab.getRegistrationId().then((rid) async {
      // FlutterPluginEngagelab.printMy("EngagelabService get registration id : $rid");
      // if(rid == '' || rid == null){
      //
      // }
      DeviceInfoPlugin deviceInfoPlugin = DeviceInfoPlugin();
      var uuid = Uuid();
      final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfoPlugin.androidInfo;
        // 使用设备信息生成 UUIDv5
        // String uniqueId = androidInfo.androidId;  // 或者可以使用设备型号 + 系统版本等
        if(Global.profile.currentAccount!.address != null){
          rid = uuid.v5(Uuid.NAMESPACE_URL, androidInfo.fingerprint + Global.profile.currentAccount!.address.toString());
        }else{
          rid = uuid.v5(Uuid.NAMESPACE_URL, androidInfo.fingerprint);
        }
      } else if (Platform.isIOS) {
        // IosDeviceInfo iosInfo = await deviceInfoPlugin.iosInfo;
        // // 使用设备的 identifierForVendor 生成 UUIDv5
        // deviceId = uuid.v5(Uuid.NAMESPACE_URL, iosInfo.identifierForVendor);
      } else {
        throw Exception('Unsupported platform');
      }
      print(Global.profile.currentAccount!.address.toString());
      print("Global.pushToken==================================" + rid);
      Global.pushToken = rid;
      try {
        if(Global.profile.currentAccount?.type != "1"){
          if(!TextUtils.isEmpty(Global.profile.currentAccount?.address)){
            Api().userAddToken(Global.profile.currentAccount?.address,rid);
          }
        }
      } catch (ex) {
        print(ex?.toString());
      }
    });
  }


}