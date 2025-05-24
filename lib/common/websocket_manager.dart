import 'dart:async';
import 'dart:convert';

import 'dart:io';
import 'dart:ui';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/call_manager.dart';
import 'package:FlutterProject/common/custom_cache_manager.dart';
import 'package:FlutterProject/common/file_utils.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/session_manager.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/message.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:web_socket_client/web_socket_client.dart';
import 'package:image/image.dart' as Img;


import '../models/contact.dart';
import '../models/session.dart';
import '../states/profile_change_notifier.dart';
import 'AppStateObserver.dart';
import 'background_service.dart';
import 'db_manager.dart';
import 'func.dart';
import 'local_notification.dart';
import 'message_manager.dart';


typedef WebSocketMessageListener = void Function(dynamic message);

class WebSocketManager{

  static WebSocket? _webSocket;
  static Timer? _timer;
  static List<WebSocketMessageListener?> _webSocketMessageListeners = [];
  static bool _connecting = false;
  static BuildContext? _context;
  static String? connectionState;
  static int lastHeartbeatTime = 0;
  static LocalNotification? localNotification;

  static const _image = const MethodChannel('image_flutter');

  static void login(BuildContext? context) async {
    try{
      Global.tempMoments = [];
      if(Global.profile.currentAccount?.type == "1"){ //观察钱包
        _timer?.cancel();
        _webSocket?.close();
        return;
      }
      if(LocalNotification.instance == null){
        localNotification = LocalNotification();
        await localNotification!.init();
      }else{
        localNotification = LocalNotification.instance;
      }
      SessionManager.cancelGroupInfoTask();
      if(_context == null){
        _context = context;
      }

      if(Global.profile.currentNetwork?.isSupportChat() == false){
        Future.delayed(Duration(milliseconds: 3000),(){
          _connecting = false;
          login(_context);
        });
        return;
      }
      if(_connecting) return;
      _connecting = true;
      if(TextUtils.isEmpty(Global.pushToken) == false){
        try{
          await Api().userAddToken(Global.profile.currentAccount?.address,Global.pushToken);
        }catch(e){
          print(e);
        }
      }
      var result = await Api().chatLogin(Global.profile.currentAccount?.address, "123456",Global.profile.currentAccount?.name);
      // BackgroundService.initializeService();
      _connecting = false;
      var url = result["wsUrl"];
      _init(url);
    }catch(e){
      Future.delayed(Duration(milliseconds: 3000),(){
        _connecting = false;
        login(_context);
      });
    }

  }

  static void _init(String? url) {
    if (TextUtils.isEmpty(url)) return;
    final uri = Uri.parse(url!);
    _timer?.cancel();
    _webSocket?.close();
    _webSocket = WebSocket(uri);
    _connect();
    _listen();
  }


  static void _connect(){
    _webSocket?.connection.listen((state){
      print('WebSocket state: "$state"');
      connectionState = state.toString();
      if(state.toString().contains("Disconnected")){
        _timer?.cancel();
      } else if(state.toString().contains("Connected") || state.toString().contains("Reconnected") ){
        lastHeartbeatTime = DateTime.now().millisecondsSinceEpoch;
        _sendHeartbeat();
        MessageManager.clearStaleData();
        // MessageManager.getServiceSessionList(_context);
        // getCurrentUserInfo(_context);

        if(Global.chatLoading != true){
          Global.chatLoading = true;
          unawaited(
              Future(() => MessageManager.getServiceSessionList(_context)).then((_) {
                Global.chatLoading = false;

              }).catchError((e) {
                Global.chatLoading = false;
              })
          );
        }
        getCurrentUserInfo(_context);
      }
    });
  }


  static void _listen(){
    _webSocket?.messages.listen((message) async{
      if(!Global.isRelease){
        // print('WebSocket message: "$message"');
      }
      handMessage(message,responseServer: true);
    });
  }

  static Future<Message?> handMessage(String message,{bool notification = true,bool responseServer = false,}) async {
    // print('推送最新通知pppppppppppppppppppppppppp');
    // print(message.toString());
    var data = jsonDecode(message);
    switch(data["command"]){
      case 13:
        lastHeartbeatTime = DateTime.now().millisecondsSinceEpoch;
        break;
      case 23: // 添加或删除会话
        var extras = data["data"]["extras"];
        Session? session = await DBManager.getSession(Global.profile.currentAccount!.address!,extras["chatId"]);
        switch(data["data"]["msgType"]){
          case 1:
            if (session == null) {
              session = Session();
            }
            session.memberNumber = extras["joinNum"];
            session.name = extras["name"];
            session.avatar = extras["avatar"];
            session.type = extras["chatType"];
            session.chatId = extras["chatId"];
            session.groupMaster = extras["owner"];
            session.lastMessage = "";
            session.time = DateTime.now().millisecondsSinceEpoch;
            session.id = await DBManager.saveSessionObject(session);
            sendSessionNotification(session);
            MessageManager.sendRead(extras["chatId"], extras["id"].toString());
            break;
          case 2:
            if(session!= null){
              // await DBManager.removeSession(session.id!);
              // session.event = 3;
              // sendSessionNotification(session);
            }
            MessageManager.sendRead(extras["chatId"], extras["id"].toString());
            break;
        }
        break;
      case 25: //消息已读
        var chatId = data["data"]["chatId"];
        var id = data["data"]["id"].toString();
        var msgId = data["data"]["msgId"];

        var list = await DBManager.getUnreadMessages(Global.profile.currentAccount!.address!,chatId);
        list?.forEach((element) {
          if(element is String){
            Message message = Message.fromJson(jsonDecode(element));
            message.status = 4;
            message.event = 2;
            DBManager.saveMessageObject(message,read: 1);
            sendMessageNotification(message);
          }
        });
        MessageManager.sendRead(chatId, id);
        break;
      case 21: //消息已读回复
        String msgId = data["data"];
        String msgStr = data["msg"];
        var msg = await DBManager.getMessageByMsgId(msgId);
        if(msg!= null){
          msg.status = 4;
          await DBManager.saveMessageObject(msg,read: 1);
          sendMessageNotification(msg);
        }
        break;
      case 29: //申请进群通知
        var applyData = data["data"];
        var session = Session();
        session.event = 5;
        sendSessionNotification(session);
        MessageManager.sendRead(applyData["chatId"],"",applyId: applyData["applyId"],msgType: 4);
        break;
      case 33: //红包过期
        var envelopeData = data["data"];
        var session = Session();
        session.event = 7;
        sendSessionNotification(session);
        Map<String,dynamic>? extras = {};
        MessageManager.sendRead(envelopeData["chatId"],"",msgType: 5);
        break;
      case 31: //禁言
        var msgType = data["data"]["msgType"];
        var extras = data["data"]["extras"];
        var session = Session();
        session.event = 6;
        session.chatId = extras["chatId"];
        session.mute = msgType == 3;
        sendSessionNotification(session);
        MessageManager.sendRead(extras["chatId"], extras["id"].toString());
        break;
      case 27:
        // var chatId = data["data"]["chatId"];
        // var id = data["data"]["id"].toString();
        // var list = await DBManager.getUnreadMessages(Global.profile.currentAccount!.address!,chatId);
        // list?.forEach((element) {
        //   if(element is String){
        //     Message message = Message.fromJson(jsonDecode(element));
        //     message.status = 3;
        //     message.event = 2;
        //     DBManager.saveMessageObject(message);
        //     sendMessageNotification(message);
        //   }
        // });
        // MessageManager.sendRead(chatId, id);
        break;
      case 12: // 消息发送成功
        String msgId = data["data"];
        String msgStr = data["msg"];
        var msg = await DBManager.getMessageByMsgId(msgId);
        if(msg!= null){
          msg.status = 3;
          await DBManager.saveMessageObject(msg);
          sendMessageNotification(msg);
        }
        break;
      case 28: // 对方上线离线
        int chatId = data["data"]["chatId"];
        int online = data["data"]["online"];
        int loginDate = data["data"]["loginDate"];
        var session = await DBManager.getSessionByCurrentUser(chatId);
        if(session != null){
          session.online = online;
          session.lastLoginTime = loginDate;
          await DBManager.saveSessionObject(session);
          sendSessionNotification(session);
        }
        break;
      case 34: // 朋友圈消息
        Global.profile.currentAccount?.getMomentsMsgCount();
        break;
      case 11:
        int chatId = data["data"]["extras"]["chatId"];
        String msgId = data["data"]["id"];
        data["data"]["id"] = null;
        Message msg = Message.fromJson(data["data"]);
        // if(msg.extras["appToken"] == Global.pushToken){
        //   return null;
        // }
        // if(msg.extras["appToken"] == Global.pushToken && data["data"]["from"] == Global.profile.currentAccount!.address!){
        //   return null;
        // }
        // print(data["data"]["from"]);
        // print(Global.profile.currentAccount!.address!);
        if(data["data"]["from"] == Global.profile.currentAccount!.address!){
          return null;
        }

        // if(msg.from == Global.profile.currentAccount?.address) return null;
        msg.chatId = chatId;
        msg.msgId = msgId;
        msg.width = msg.extras["width"];
        msg.height = msg.extras["height"];
        msg.length = msg.extras["length"];
        msg.duration = msg.extras["duration"];
        if(msg.extras["msgType"] != null){
          msg.msgType = msg.extras["msgType"];
        }
        if(TextUtils.isEmpty(msg.to)){
          msg.to = Global.profile.currentAccount?.address;
        }

        var save = true;
        var notice = true;
        var addCount = true;


        Session? session = await DBManager.getSession(Global.profile.currentAccount!.address!, msg.chatId!);
        if(session == null || TextUtils.isEmpty(session.name)){
          if(session == null){
            session = Session();
          }
          if(msg.chatType == 1){
            var result = await Api().chatGroupInfo(Global.profile.currentAccount?.address, msg.chatId);
            session.groupMaster = result["owner"];
            session.avatar = result["avatar"];
            session.memberNumber = result["joinNum"];
            session.backImg = result["backImg"];
            session.des = result["des"];
            session.chatId = result["chatId"];
            session.name = result["name"];
            session.owner = Global.profile.currentAccount?.address;
          }
        }

        try{
          var contact = await DBManager.getGroupContact(msg.from);
          if(contact == null){
            var result = await Api().chatUserInfo(msg.from);
            if(msg.chatType == 1){
              msg.avatar = result["avatar"];
              msg.fromName = result["nickName"];
            }else{
              msg.avatar = result["avatar"];
              msg.fromName = result["nickName"];
              if(msg.from != Global.profile.currentAccount?.address){
                session.name = result["nickName"];
                session.avatar = result["avatar"];
                session.sex = result["sex"];
              }
            }
            await DBManager.saveGroupContact(msg.from, result);
          }else{
            var gc = jsonDecode(contact);
            if(msg.chatType == 1){
              msg.avatar = gc["avatar"];
              msg.fromName = gc["nickName"];
            }else{
              msg.avatar = gc["avatar"];
              msg.fromName = gc["nickName"];
              if(msg.from != Global.profile.currentAccount?.address){
                session.name = gc["nickName"];
                session.avatar = gc["avatar"];
                session.sex = gc["sex"];
              }
            }
          }
        }catch(e){
          print(e);
        }


        if(msg.chatType == 2){
          if(!TextUtils.isEmpty(msg.avatar)){
            session.avatar = msg.avatar;
          }
        }

        session.type = msg.chatType;
        session.chatId = msg.chatId;

        session.time = msg.createTime;
        Provider.of<UserModel>(_context!, listen: false).account = Global.profile.currentAccount;
        if(msg.chatType == 2){
          if(msg.from != Global.profile.currentAccount?.address){
            if(!TextUtils.isEmpty(msg.to)){
              session.owner = msg.to;
            }
            if(!TextUtils.isEmpty(msg.from)){
              session.contact = msg.from;
            }
            session.messageNickname = session.name;
            Contact? contact = await DBManager.getContact( Global.profile.currentAccount!.address!, msg.from!);
            if(contact == null){
              contact = Contact();
              contact.address = msg.from;
              if(session.type == 2){
                contact.chatId = session.chatId;
              }
              await DBManager.saveContactObj(contact);
            }
          }else{
            if(!TextUtils.isEmpty(msg.from)){
              session.owner = msg.from;
            }
            if(!TextUtils.isEmpty(msg.to)){
              session.contact = msg.to;
            }
            session.messageNickname = null;
            Contact? contact = await DBManager.getContact( Global.profile.currentAccount!.address!, msg.to!);
            if(contact == null){
              contact = Contact();
              var result = await Api().chatUserInfo(msg.to!);
              contact.address = msg.to;
              if(session.type == 2){
                contact.nickname = result["nickName"];
                session.name = result["nickName"];
                contact.chatId = session.chatId;
              }
              await DBManager.saveContactObj(contact);
            }
          }
        }else{
          session.contact = null;
          session.messageNickname = msg.fromName;
        }







        if(msg.extras["userRemark"] != null && session.type == 2){
          if(!TextUtils.isEmpty(msg.extras["userRemark"])){
            if(msg.from != Global.profile.currentAccount?.address){
              msg.fromName = msg.extras["userRemark"];
              session.messageNickname = msg.extras["userRemark"];
            }else{
              session.messageNickname = null;
              msg.fromName = Global.profile.currentAccount?.name;
            }
          }
        }

        if(msg.extras["userRemark"] != null && session.type == 1){
          if(!TextUtils.isEmpty(msg.extras["userRemark"])){
            msg.fromName = msg.extras["userRemark"];
          }
        }

        switch(msg.msgType){
          case 11:
            if(session.type == 1){
              session.lastMessage = LanguageLocalizations.of(_context).side_withdraw_message;
            }else{
              session.lastMessage = LanguageLocalizations.of(_context).withdraw_message;
            }
            Message? m = await DBManager.getMessage( Global.profile.currentAccount!.address!, msg.msgId!);
            if(m != null){
              m.revoke = true;
              await DBManager.saveMessageObject(m);
            }
            await DBManager.saveSessionObject(session);
            sendSessionNotification(session);
            WebSocketManager.sendMessageNotification(msg);
            return null;
          case 17:
          case 18:
            if(msg.extras["type"] == "offer"){
              if(Global.isCalling != true){
                session.setLastMessage(msg, _context);
                if(AppStateObserver.isInBackground){
                  localNotification?.showNotification(session.name, session.lastMessage,jsonEncode(data["data"]));
                }
                session.online = 1;
                if(msg.extras["callType"] == 1){
                  CallManager.openVoiceCall(_context!,arguments: {"session":session,"invite":false,"sessionId":msg.extras["sessionId"]});
                  // Navigator.of(_context!).pushNamed("voice_call",arguments: {"session":session,"invite":false,"sessionId":msg.extras["sessionId"]});
                }else{
                  CallManager.openVideoCall(_context!,arguments: {"session":session,"invite":false,"sessionId":msg.extras["sessionId"]});
                  // Navigator.of(_context!).pushNamed("video_call",arguments: {"session":session,"invite":false,"sessionId":msg.extras["sessionId"]});
                }
                Future.delayed(Duration(milliseconds: 500),(){
                  sendMessageNotification(msg);
                });
              }

            }else if(msg.extras["type"] == "bye"){
              if(AppStateObserver.isInBackground){
                if(msg.extras["callType"] == 1){
                  CallManager.cancelVoiceCall();
                }else{
                  CallManager.cancelVideoCall();
                }
              }else{
                session.setLastMessage(msg, _context);
                await DBManager.saveSessionObject(session);
                sendSessionNotification(session);
                sendMessageNotification(msg);
                if(msg.extras["callType"] == 1){
                  CallManager.closeVoiceCall();
                }else{
                  CallManager.closeVideoCall();
                }
              }
            }else{
              sendMessageNotification(msg);
            }
            return null;
          case 22:
            if(msg.extras["envelopeMaster"] == Global.profile.currentAccount?.address){
              var detail = await Api().envelopeDetail(Global.profile.currentAccount?.address, msg.extras["redpacketNum"]);
              msg.extras["envelopeCount"] = detail["totalCount"];
              msg.extras["envelopeReceiveCount"] = detail["count"];
              await DBManager.saveMessageObject(msg);
              _webSocketMessageListeners.forEach((element) {
                if(element != null){
                  element(msg);
                }
              });
            }
            return null;
          case 25:
            var users = msg.extras["callUsers"] as List?;
            users?.forEach((element) {
              if(element["address"] == Global.profile.currentAccount?.address){
                var textMessage = msg.fromName! + "@" + LanguageLocalizations.of(getCurrentContext()).you;
                localNotification?.showNotification(session?.name, textMessage,jsonEncode(data["data"]));
              }
            });
            notice = false;
            break;
          case 26:
            var quoteMsgId = msg.extras["quoteMsgId"];
            var qm = await DBManager.getMessageByMsgId(quoteMsgId);
            msg.quoteMessage = qm;
            break;
          case 27:
            var msgIds = msg.extras["msgIds"];
            var clear = msg.extras["clear"];
            if(clear == true){
              await DBManager.removeContactMessages(Global.profile.currentAccount!.address!, msg.chatId!);
              session.lastMessage = "";
              session.messageNickname = "";
              session.unreadCount = 0;
            }else{
              if(!TextUtils.isEmpty(msgIds)){
                var ids = msgIds.toString().split(",");
                for(var i = 0;i<ids.length;i++){
                  await DBManager.removeMessageByMsgId(ids[i]);
                  if(i == ids.length - 1){
                    var m = await DBManager.getMessages(Global.profile.currentAccount!.address!, msg.chatId!,size: 1);
                    if(m != null && m.length > 0){
                      Message message = Message.fromJson(jsonDecode(m[0] as String));
                      session.setMessageType(message);
                      session.messageNickname = message.fromName;
                    }else{
                      session.lastMessage = "";
                      session.messageNickname = "";
                      session.unreadCount = 0;
                    }
                  }
                }
              }
            }

            save = false;
            notice = false;
            addCount = false;
            break;
        }

        if(addCount){
          session.unreadCount = (session.unreadCount ?? 0) + 1;
          Global.profile.currentAccount?.unreadCount = (Global.profile.currentAccount?.unreadCount ?? 0) + 1;

        }
        // print("未读数量3 ${Global.profile.currentAccount?.unreadCount} ${msg.content}");
        session.event = 1;

        try{
          switch(msg.msgType){
            case 3:
            case 4:
              var file = await CustomCacheManager.instance.getSingleFile(msg.content!);
              msg.path = file.path;
              break;
            case 5:
              CustomCacheManager.instance.getSingleFile(msg.content!);
              // var file = await CustomCacheManager.instance.getSingleFile(msg.content!);
              // String? thumbnailPath = await VideoThumbnail.thumbnailFile(
              //     video: file.path,
              //     imageFormat: ImageFormat.PNG,
              //     maxWidth: 200,
              //     maxHeight: 500,
              //     quality: 60);
              msg.thumbnail = msg.extras["thumbnail"];
              msg.progress = 0;
              // msg.path = file.path;
              break;
            case 6:
              msg.thumbnail = msg.extras["thumbnail"]  ?? msg.content;
              CustomCacheManager.instance.getSingleFile(msg.content!);
              // var file = await CustomCacheManager.instance.getSingleFile(msg.content!);
              // msg.thumbnail = file.path;
              // msg.path = file.path;
              break;
            case 9:
              break;
          }
        }catch(e){
          print(e);
        }

        if(save){
          await DBManager.saveMessageObject(msg);
        }


        session.setLastMessage(msg, _context);
        await DBManager.saveSessionObject(session);

        if(!notification){
          if(Global.currentSession?.chatId == session.chatId){
            _webSocketMessageListeners.forEach((element) {
              if(element != null){
                element(msg);
              }
            });
          }
          return msg;
        }

        _webSocketMessageListeners.forEach((element) {
          if(element != null){
            element(msg);
          }
        });

        _webSocketMessageListeners.forEach((element) {
          if(element != null){
            element(session);
          }
        });


        try{
          MessageManager.sendReceived(session.chatId, msgId);
        }catch(e){

        }

        try{
          Map<String,dynamic> payload = {};
          payload["type"] = "session";
          payload["session"] = session;
          if(Global.currentSession?.chatId != session.chatId && session.reminder == true && notice){
            localNotification?.showNotification(session.name, session.lastMessage,jsonEncode(data["data"]));
          }
        }catch(e){
          print(e);
        }

        return msg;
      case 17:
      case 18:
        _webSocketMessageListeners.forEach((element) {
          if(element != null){
            element(message);
          }
        });
        break;
      default:
        _webSocketMessageListeners.forEach((element) {
          if(element != null){
            element(message);
          }
        });
        break;

    }
    return null;
  }

  static void addMessageListener(WebSocketMessageListener? webSocketMessageListener){
    if(_webSocketMessageListeners.contains(webSocketMessageListener)){
      return;
    }
    _webSocketMessageListeners.add(webSocketMessageListener);
  }

  static void removeMessageListener(WebSocketMessageListener? webSocketMessageListener){
    _webSocketMessageListeners.remove(webSocketMessageListener);
  }

  static void sendSessionNotification(Session? session){
    _webSocketMessageListeners.forEach((element) {
      if(element != null){
        element(session);
      }
    });
  }

  static void sendMessageNotification(Message? message){
    _webSocketMessageListeners.forEach((element) {
      if(element != null){
        element(message);
      }
    });
  }

  static bool isConnected(){
    if(_webSocket == null)return false;
    return _webSocket!.connection.state.toString().contains("Connected") || _webSocket!.connection.state.toString().contains("Reconnected") ;
  }

  static void close(){
    _timer?.cancel();
    _webSocket?.close();
    // _webSocketMessageListeners.clear();
  }

  static void sendStringMessage(String? message){
    _webSocket?.send(message);
  }

  static void sendMessage(Message? message){
    var map = {};
    map["from"] = message?.from;
    map["to"] = message?.to;
    map["cmd"] = message?.cmd;
    map["createTime"] = message?.createTime;
    map["msgType"] = message?.msgType;
    map["chatType"] = message?.chatType;
    map["groupId"] = message?.chatId;
    map["content"] = message?.content;
    map["extras"] = message?.extras;
    map["id"] = message?.msgId;
    map["appType"] = Platform.isIOS ? "ios" : "android";
    map["appToken"] = Global.pushToken;
    if(map["extras"] == null){
      map["extras"] = {};
    }
    map["extras"]["appType"] = Platform.isIOS ? "ios" : "android";
    map["extras"]["appToken"] = Global.pushToken;
    print("sendMessage ${jsonEncode(map)}");
    _webSocket?.send(jsonEncode(map));
  }

  static void send(dynamic message){
    message["appType"] = Platform.isIOS ? "ios" : "android";
    message["appToken"] = Global.pushToken;
    if(message["extras"] == null){
      message["extras"] = {};
    }
    message["extras"]["appType"] = Platform.isIOS ? "ios" : "android";
    message["extras"]["appToken"] = Global.pushToken;
    print("sendMessage ${jsonEncode(message)}");
    _webSocket?.send(jsonEncode(message));
  }

  static Future<void> sendTextMessage(String? text,Session? session,{bool save = true,int? msgType}) async {
    Message message = Message();
    message.from = Global.profile.currentAccount?.address;
    message.to = session?.contact;
    message.cmd = 11;
    message.createTime = DateTime.now().millisecondsSinceEpoch;
    message.msgType = 1;
    message.chatType = session?.type;
    message.groupId = session?.chatId?.toString();
    message.chatId = session?.chatId;
    message.content = text;
    message.msgId = Uuid().v1();
    message.extras["chatId"] = session?.chatId;
    if(msgType!= null){
      message.extras["msgType"] = msgType;
    }
    if(save){
      await DBManager.saveMessageObject(message);
    }
    sendMessage(message);
  }

  static void _sendHeartbeat(){
    var map = {};
    map["cmd"] = 13;
    map["hbbyte"] = "1";
    String data = "{\"cmd\":13,\"hbbyte\":1}";
    _timer = Timer.periodic(Duration(seconds: 20), (callback) {
      if(DateTime.now().millisecondsSinceEpoch - lastHeartbeatTime > 30000){
        login(_context);
        return;
      }
      // print(jsonEncode(map));
      _webSocket?.send(jsonEncode(map));
    });
  }

  static Future<String?> createAvatar1(String? address) async {
    return null;
    String result = await _image.invokeMethod('createAvatar', {
      "address": address,
    });
    print(result);
    return result;
  }

  static MethodChannel getImageMethodChannel(){
    return _image;
  }

}