


import 'dart:convert';
import 'dart:isolate';

import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../models/account.dart';
import '../models/session.dart';
import 'api.dart';
import 'db_manager.dart';
import 'global.dart';

class SessionManager{

  static List<SessionGroupInfoTask> sessionGroupInfoTasks = [];

  static void loadGroupInfo(Session? session) async {
    if(session?.type != 1)return;
    var sessionGroupInfoTask = SessionGroupInfoTask(session,Global.profile.currentAccount,(value){
      print("sessionGroupInfoTasks.remove");
      sessionGroupInfoTasks.remove(value);
    },WebSocketManager.getImageMethodChannel());
    sessionGroupInfoTasks.add(sessionGroupInfoTask);
    sessionGroupInfoTask.preloadGroupInfo();
  }

  static void cancelGroupInfoTask(){
    sessionGroupInfoTasks.forEach((element) {
      element.cancel();
    });
    sessionGroupInfoTasks.clear();
  }

}


class SessionGroupInfoTask{

  Session? session;
  Account? account;
  List<dynamic> _userList = [];
  late Isolate isolate;
  ValueChanged<SessionGroupInfoTask>? callback;
  final MethodChannel? methodChannel;
  RootIsolateToken rootIsolateToken = RootIsolateToken.instance!;

  SessionGroupInfoTask(this.session,this.account,this.callback,this.methodChannel);

  Future<void> preloadGroupInfo() async {
    await getGroupInfo();
    await getUserInfoList();
    if(callback != null){
      callback!(this);
    }
  }

  Future<void> runInIsolate() async {
    // ReceivePort receivePort = ReceivePort();
    // BackgroundIsolateBinaryMessenger.ensureInitialized(rootIsolateToken);
    // isolate = await Isolate.spawn(preloadGroupInfo, receivePort.sendPort);
    // final task = this;
    // receivePort.listen((message) {
    //   if (message is Session) {
    //     WebSocketManager.sendSessionNotification(session);
    //   }
    //   if(callback != null){
    //     callback!(task);
    //   }
    //   isolate.kill(priority: Isolate.immediate);
    // });
  }

  void cancel(){

  }


  Future<void> getGroupInfo() async {
    try{
      var result = await Api().chatGroupInfo(account?.address, session?.chatId);
      session?.memberNumber = result["joinNum"];
      session?.name = result["name"];
      session?.des = result["des"];
      session?.backImg = result["backImg"];
      session?.groupMaster = result["owner"];
      if(!TextUtils.isEmpty(result["avatar"])){
        session?.avatar = result["avatar"];
      }
      session?.event = 2;
    }catch(e){
      print(e);
    }
  }



  Future<void> getUserInfoList() async {
    List userList = await Api().chatGroupUserList(account?.address, session?.chatId);
    for(var element in userList){
      if(TextUtils.isEmpty(element["avatar"])){
        element["avatar"] = await createAvatar(element["address"]);
      }
      await DBManager.saveGroupAllContact("${account!.address! + session!.chatId.toString()}", userList, account!.address!);
      if(!element["avatar"].toString().startsWith("http")){
        element["avatarBytes"] = base64Decode(element["avatar"]);
      }
      _userList = userList;
    }
  }

  Future<String?> createAvatar(String? address) async {
    String result = await methodChannel!.invokeMethod('createAvatar', {
      "address": address,
    });
    print(result);
    return result;
  }

}