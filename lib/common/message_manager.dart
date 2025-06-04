

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/session_manager.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../i10n/localization_intl.dart';
import '../models/message.dart';
import '../models/session.dart';
import '../states/profile_change_notifier.dart';
import 'api.dart';
import 'db_manager.dart';
import 'global.dart';

class MessageManager{


  static void clearStaleData() async {
    try{
      var result = await DBManager.getSessions(Global.profile.currentAccount?.address);
      List<Session> sessions = [];
      result?.forEach((element) {
        if(element is String){
          Session item = Session.fromJson(jsonDecode(element));
          sessions.add(item);
        }
      });
      sessions.forEach((element) async {
        element.autoClearMessage();
      });
    }catch(e){
      print(e);
    }
  }

  static void getServiceSessionList(BuildContext? context) async {
    try{
      print("getServiceSessionList");
      var sessions = await DBManager.getSessions(Global.profile.currentAccount?.address);
      Map<String,int?> unreadCountMap = {};
      List<Session> sessionList = [];
      sessions?.forEach((s){
        Session session = Session.fromJson(jsonDecode(s as String));
        unreadCountMap[session.chatId.toString()] = session.unreadCount;
        sessionList.add(session);
        // if(session.type == 1){
        //   SessionManager.loadGroupInfo(session);
        // }
      });
      Global.sessions = sessionList;

      var result = await Api().chatSessionListAllV2(Global.profile.currentAccount?.address);

      if(result["address"].toString().toUpperCase() != Global.profile.currentAccount?.address.toString().toUpperCase()){
        return;
      }
      // if(sessionList.isEmpty){
      //   result = await Api().chatSessionListAll(Global.profile.currentAccount?.address);
      // }else{
      //   result = await Api().chatSessionListV1(Global.profile.currentAccount?.address);
      // }
      // logPrint(jsonEncode(result));
      // print(result);
      int count = 0;
      unreadCountMap.forEach((key, value) {
        count = count + (value ?? 0);
      });
      Global.profile.currentAccount?.unreadCount = count;
      print("未读数量==================== ${count}");
      Provider.of<UserModel>(context!, listen: false).account = Global.profile.currentAccount;
      var list = (result["list"] as List);
      // for(int i = sessionList.length - 1;i > 0;i--){ //删除已解散的会话
      //   bool have = false;
      //   var s = sessionList[i];
      //   if(s.id == null){
      //     DBManager.removeChatIdSession(Global.profile.currentAccount!.address!,s.chatId!);
      //     sessionList.removeAt(i);
      //     break;
      //   }
      //   for(var element in list){
      //     if(element["chatId"] == s.id){
      //       have = true;
      //     }
      //   }
      //   if(!have){
      //     sessionList.removeAt(i);
      //     if(s.id!= null){
      //       DBManager.removeSession(s.id!);
      //     }
      //   }
      // }
      for(var element in list){
        Session? session;
        sessionList.forEach((s){
          if(element["chatId"] == s.chatId){
            session = s;
          }
        });
        if(session == null){
          session = Session();
          if(element["chatType"] == 1){
            var result = await Api().chatGroupInfo(Global.profile.currentAccount?.address, element["chatId"]);
            session?.groupMaster = result["owner"];
            session?.avatar = result["avatar"];
            session?.memberNumber = result["joinNum"];
            session?.backImg = result["backImg"];
            session?.des = result["des"];
            session?.chatId = result["chatId"];
            session?.name = result["name"];
            session?.lastMessage = element["lastMsgResume"];
            session?.type = 1;
            // SessionManager.loadGroupInfo(session);
          }else if(element["chatType"] == 2){
            session?.avatar = element["avatar"];
            session?.chatId = element["chatId"];
            session?.name = element["name"];
            session?.contact = element["address"];
            session?.lastMessage = element["lastMsgResume"];
            session?.type = 2;
            session?.time = DateTime.parse(element["lastSendTime"]).millisecondsSinceEpoch;
          }
          session?.owner = Global.profile.currentAccount?.address;
          await session?.setUnreadMessage(element,context);
          // session?.id = await DBManager.saveSessionObject(session!);
        }
        // if(element["notReadCount"] > 0){
        //   session = await getUnreadMessages(session);
        // }
        var m = await DBManager.getMessages(Global.profile.currentAccount!.address!, session!.chatId!,size: 1);
        if(m == null || m.length <= 0){
          session?.lastHistoryId = null;
        }
        if(session?.lastHistoryId == null && m != null){
          if(m!= null && m.length >0){
            Message messageLast = Message.fromJson(jsonDecode(m[0] as String));
            session?.lastHistoryId = messageLast.msgId;
          }
        }
        if(element["notReadCount"] > 0){
          session = await getUnreadMessages(session);
          if(session == null){
            continue;
          }
        }
        await DBManager.saveSessionObject(session!);

        WebSocketManager.sendSessionNotification(session);
      }
      Global.sessions = sessionList;
    }catch(e){
      print(e);
    }
  }


  // static Future<Session?> getUnreadMessages(Session? session) async {
  //   try{
  //     // List<Object?>? msgList = await DBManager.getMessages(Global.profile.currentAccount!.address!, session!.chatId!,size: 5);
  //     //
  //     // String? msgListString;
  //     // if(msgList != null && msgList.length > 0){
  //     //   msgListString = jsonEncode(msgList);
  //     // }
  //     print('chatUnreadListV1=start=${DateTime.now().millisecondsSinceEpoch}');
  //     var list = await Api().chatUnreadListV1(Global.profile.currentAccount!.address!,chatId: session?.chatId);
  //     print('chatUnreadListV1=end=${DateTime.now().millisecondsSinceEpoch}');
  //
  //     // return null;
  //
  //     var dataList = list as List;
  //     String ids = "";
  //     // for(var element in dataList){
  //     for(int i = 0 ; i < dataList.length ; i++){
  //       var element = dataList[i];
  //       // 非本人地址
  //       if(element['extras']['toUser'].toString().toLowerCase() != Global.profile.currentAccount!.address!.toLowerCase()){
  //         print("非本人地址${element['extras']['toUser'].toString().toLowerCase()}====${Global.profile.currentAccount!.address!.toLowerCase()}");
  //         return null;
  //       }
  //       var data = {};
  //       data["command"] = 11;
  //       data["data"] = element;
  //       // if(msgListString == null || msgListString.contains(element["id"]) == false){
  //       // }
  //       var message = await WebSocketManager.handMessage(jsonEncode(data),notification: false);
  //       if(message != null){
  //         ids = ids + "${message.msgId},";
  //       }
  //     }
  //     session = await DBManager.getSession(Global.profile.currentAccount!.address!,session!.chatId!);
  //     if(ids.contains(",")){
  //       ids = ids.substring(0,ids.length-1);
  //     }
  //     if(!TextUtils.isEmpty(ids)){
  //       MessageManager.sendReceived(session?.chatId, ids);
  //     }
  //     return session;
  //   }catch(e){
  //     print(e);
  //     print("ttttt");
  //   }
  // }
  static Future<Session?> getUnreadMessages(Session? session) async {
    try{
      // List<Object?>? msgList = await DBManager.getMessages(Global.profile.currentAccount!.address!, session!.chatId!,size: 5);
      //
      // String? msgListString;
      // if(msgList != null && msgList.length > 0){
      //   msgListString = jsonEncode(msgList);
      // }

      // var list = await Api().chatNotreadListV3(Global.profile.currentAccount!.address!,chatId: session?.chatId,msg_uuid:"",pageSize: 30);
      // var dataList = list as List;
      // String ids = "";
      // // 有下一页，做个标记，用于分页拉取历史
      // if(dataList.length >= 30){
      //   dataList[dataList.length-1]["extras"]["isMore"] = true;
      // }
      // for(var element in dataList){
      //   var data = {};
      //   data["command"] = 11;
      //   data["data"] = element;
      //   // if(msgListString == null || msgListString.contains(element["id"]) == false){
      //   // }
      //   var message = await WebSocketManager.handMessage(jsonEncode(data),notification: false);
      //   if(message != null){
      //     ids = ids + "${message.msgId},";
      //   }
      // }
      // session = await DBManager.getSession(Global.profile.currentAccount!.address!,session!.chatId!);
      // if(ids.contains(",")){
      //   ids = ids.substring(0,ids.length-1);
      // }
      // MessageManager.sendReceived(session?.chatId, ids);
      // return session;


      var list = await Api().chatMsgListV2(Global.profile.currentAccount!.address!,chatId: session?.chatId,msg_uuid: session?.lastHistoryId);
      if(list["address"].toString().toUpperCase() != Global.profile.currentAccount?.address.toString().toUpperCase()){
        return null;
      }
      list = list["list"];
      var dataList = list as List;

      final existingMessages;
      if(session?.lastHistoryId == null){
        existingMessages = <String>{};
      }else{
        existingMessages = await DBManager.getMessageIdsAfterTargetMessage(
          userId: Global.profile.currentAccount!.address!,
          chatId: session!.chatId!,
          targetMsgId: session!.lastHistoryId!,
        );
      }


      String ids = "";
      try{
        for(var element in dataList){
          if(existingMessages.contains(element["id"]) == true ){
            continue;
          }
          var data = {};
          data["command"] = 11;
          data["data"] = element;
          // if(msgListString == null || msgListString.contains(element["id"]) == false){
          // }
          var message = await WebSocketManager.handMessage(jsonEncode(data),notification: false);
          if(message != null){
            ids = ids + "${message.msgId},";
          }
        }
      }catch(er){

      }

      session = await DBManager.getSession(Global.profile.currentAccount!.address!,session!.chatId!);
      if(dataList.length > 0){
        session?.lastHistoryId = dataList[dataList.length-1]["id"];
        await DBManager.saveSessionObject(session!);
      }else{
        return null;
      }

      if(ids.contains(",")){
        ids = ids.substring(0,ids.length-1);
      }
      MessageManager.sendReceived(session?.chatId, ids);
      return session;

    }catch(e){
      return null;
      print(e);
    }
  }


  // 上传文件并发送消息
  static Future<void> uploadFileAndSendMessage(BuildContext context,Session? session,Message message,{State? state}) async {
    session?.setLastMessage(message,context);
    int? id = await DBManager.saveMessageObject(message);
    if(message.status != 2){
      try{
        switch(message.msgType){
          case 3:
            var result = await Api(context).upLoadFile(File(message.path!), Global.profile.currentAccount?.address);
            message.url = result["url"];
            message.extras["fileId"] = result["fileId"];
            message.content = result["url"];
            break;
          case 4:
            var result = await Api(context).upLoadFile(File(message.path!), Global.profile.currentAccount?.address);
            message.url = result["url"];
            message.extras["fileId"] = result["fileId"];
            message.content = result["url"];
            break;
          case 5:
          case 6:
            var thumbnail = await Api(context).upLoadFile(File(message.thumbnailPath!), Global.profile.currentAccount?.address,progressCallback: (count, total){

            });
            var result = await Api(context).upLoadFile(File(message.path!), Global.profile.currentAccount?.address,progressCallback: (count, total){
              print("progress count $count total $total");
              message.progress = (count * 100 / total);
              WebSocketManager.sendMessageNotification(message);
            });
            message.url = result["url"];
            message.extras["fileId"] = result["fileId"];
            message.extras["thumbnail"] = thumbnail["url"];
            message.thumbnail = thumbnail["url"];
            message.content = result["url"];
            WebSocketManager.sendMessageNotification(message);
            break;
        }
      }catch(e){
        message.status = 2;
        WebSocketManager.sendMessageNotification(message);
        print(e);
      }
    }

    if(message.status != 2){
      message.status = 0;
    }

    message.id = id;
    await DBManager.saveMessageObject(message);
    session?.messageNickname = "";
    await DBManager.saveSessionObject(session!);
    WebSocketManager.sendSessionNotification(session); // debug
    if(message.status != 2){
      message.status = 0;
      WebSocketManager.sendMessage(message);
    }

    Future.delayed(Duration(milliseconds: 10000),() async {
      var msg = await DBManager.getMessageByMsgId(message.msgId!);
      print(msg?.status);
      print("msg.status");
      if(msg?.status != 3 && msg?.status != 4){
        msg?.status = 2;
        WebSocketManager.sendMessageNotification(msg);
      }
    });

  }

  static Future<void> sendMessage(BuildContext context,String? content,Session? session,{int? msgType = 1,int? id,String? msgId,Map<String,dynamic>? extras,bool save = true}) async {
    Message message = Message();
    message.id = id;
    message.from = Global.profile.currentAccount?.address;
    message.avatar = Global.profile.currentAccount?.avatar ;
    // message.avatarBytes = Global.profile.currentAccount?.avatarBytes;
    message.to = session?.contact;
    message.cmd = 11;
    message.createTime = DateTime.now().millisecondsSinceEpoch;
    message.msgType = msgType;
    switch(msgType){
      case 11:
        message.revoke = true;
        break;
    }
    message.fromName = Global.profile.currentAccount?.name;
    message.chatType = session?.type;
    message.groupId = session?.chatId?.toString();
    message.chatId = session?.chatId;
    message.content = content;
    message.msgId = msgId ?? Uuid().v1();
    extras?.forEach((key, value) {
      message.extras[key] = value;
    });
    message.extras["chatId"] = session?.chatId;
    message.extras["fromName"] = message.fromName;
    session?.setLastMessage(message, context);
    session?.time = message.createTime;
    switch(msgType){
      case 11:
        session?.lastMessage = LanguageLocalizations.of(context).you_withdraw_message;
        break;
    }
    if(!WebSocketManager.isConnected()){
      message.status = 2;
    }
    if(save){
      await DBManager.saveSessionObject(session!);
      await DBManager.saveMessageObject(message);
      WebSocketManager.sendSessionNotification(session);
      if(message.revoke != true){
        WebSocketManager.sendMessageNotification(message);
      }
    }
    if(message.status != 2){
      WebSocketManager.sendMessage(message);
    }
  }


  //重发消息
  static Future<void> resendMessage(BuildContext context,Session? session,Message message,{ProgressCallback? progressCallback}) async {
    try{
      session?.setLastMessage(message, context);
      message.createTime = DateTime.now().millisecondsSinceEpoch;
      message.status = 0;
      if(!WebSocketManager.isConnected()){
        message.status = 2;
      }
      if(message.status != 2){
        switch(message.msgType){
          case 4:
            var result = await Api(context).upLoadFile(File(message.path!), Global.profile.currentAccount?.address);
            message.url = result["url"];
            message.extras["fileId"] = result["fileId"];
            message.content = result["url"];
            break;
          case 5:
          case 6:
            var thumbnail = await Api(context).upLoadFile(File(message.thumbnailPath!), Global.profile.currentAccount?.address,progressCallback: (count, total){

            });
            var result = await Api(context).upLoadFile(File(message.path!), Global.profile.currentAccount?.address,progressCallback: progressCallback);
            message.url = result["url"];
            message.extras["fileId"] = result["fileId"];
            message.extras["thumbnail"] = thumbnail["url"];
            message.thumbnail = thumbnail["url"];
            message.content = result["url"];
            break;
        }
      }
    }catch(e){
      message.status = 2;
      print(e);
    }
    message.cmd = 11;
    await DBManager.saveSessionObject(session!);
    await DBManager.saveMessageObject(message);
    WebSocketManager.sendSessionNotification(session);
    if(message.revoke != true){
      WebSocketManager.sendMessageNotification(message);
    }
    if(message.status != 2){
      WebSocketManager.sendMessage(message);
    }
  }


  //发送文本消息
  static void sendTextMessage(String? content,Session? session){
    Message message = Message();
    message.from = Global.profile.currentAccount?.address;
    message.to = session?.contact;
    message.cmd = 11;
    message.createTime = DateTime.now().millisecondsSinceEpoch;
    message.msgType = 1;
    message.chatType = session?.type;
    message.groupId = session?.chatId?.toString();
    message.chatId = session?.chatId;
    message.content = content;
    message.msgId = Uuid().v1();
    message.extras["chatId"] = session?.chatId;
    DBManager.saveMessageObject(message);
    WebSocketManager.sendMessage(message);
  }


  //发送已接收
  static void sendReceived(int? chatId,String? msgIds){
    Map<String,dynamic> message = {};
    message["cmd"] = 21;
    message["msgType"] = 3;
    message["id"] = Uuid().v1();
    Map<String,dynamic> extras = {};
    extras["chatId"] = chatId;
    extras["msgIds"] = msgIds;
    extras["address"] = Global.profile.currentAccount?.address;
    message["extras"] = extras;
    WebSocketManager.send(message);
  }

  //发送已读
  static void sendRead(int? chatId,String? msgIds,{int msgType = 2,int? applyId,Map<String,dynamic>? extras}){
    Map<String,dynamic> message = {};
    message["cmd"] = 21;
    message["msgType"] = msgType;
    message["id"] = Uuid().v1();
    if(extras == null){
      extras = {};
    }
    extras["chatId"] = chatId;
    extras["id"] = msgIds;
    extras["msgIds"] = msgIds;
    extras["address"] = Global.profile.currentAccount?.address;
    extras["applyId"] = applyId;
    message["extras"] = extras;
    WebSocketManager.send(message);
  }



  static Future<dynamic> relay(BuildContext context,Message? source,Session? session) async {
    Message message = Message();
    message.from = Global.profile.currentAccount?.address;
    message.to = session?.contact;
    message.cmd = 11;
    message.chatId = session?.chatId;
    message.groupId = session?.chatId?.toString();
    message.msgType = source?.msgType;
    message.chatType = session?.type;
    message.createTime = DateTime.now().millisecondsSinceEpoch;
    message.thumbnail = source?.thumbnail;
    message.content = source?.content;
    message.width = source?.width;
    message.height = source?.height;
    message.duration = source?.duration;
    message.url = source?.url ?? source?.content ;
    message.path = source?.path;
    message.length = source?.length;
    message.extras = source?.extras;
    message.msgId = Uuid().v1();
    message.extras["nickname"] = Global.profile.currentAccount?.name;
    message.extras["fromName"] = Global.profile.currentAccount?.name;
    message.extras["chatId"] = session?.chatId;
    session?.time = DateTime.now().millisecondsSinceEpoch;
    WebSocketManager.sendMessage(message);
    session?.setLastMessage(message, context);
    await DBManager.saveMessageObject(message);
    await DBManager.saveSessionObject(session!);
    WebSocketManager.sendSessionNotification(session);
    WebSocketManager.sendMessageNotification(message);
    Navigator.pushNamedAndRemoveUntil(
        context,
        'session',
        ModalRoute.withName('/'),arguments:  {"session":session}
    );
  }



}