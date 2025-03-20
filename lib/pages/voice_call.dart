import 'dart:async';
import 'dart:io';

import 'package:FlutterProject/common/call_manager.dart';
import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/message_manager.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/models/message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:uuid/uuid.dart';
import 'package:vibration/vibration.dart';

import '../common/rtc/signaling.dart';
import '../common/websocket_manager.dart';
import '../models/session.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/smart_audio_player.dart';

class VoiceCallScreen extends StatefulWidget {

  _VoiceCallScreenState? _voiceCallScreenState;
  final Map? arguments;

  VoiceCallScreen({
    Key? key,
    @required this.arguments,
  }) : super(key: key);


  @override
  State createState() => _voiceCallScreenState = _VoiceCallScreenState();

  void setVisible(bool visible){
    _voiceCallScreenState?.setVisible(visible);
  }

  void dispose(){
    _voiceCallScreenState?.exit();
  }

  void cancel(){
    _voiceCallScreenState?.cancel();
  }

}

class _VoiceCallScreenState extends State<VoiceCallScreen>  with RouteAware{

  // rtc 信令对象
  Signaling? _rtcSignaling;

  // 本地设备名称
  String _displayName = '${Platform.localeName.substring(0, 2)} + ( ${Platform.operatingSystem} )';
  // 房间内的
  List<dynamic>? _peers;


  bool? _inCalling;
  bool? _invite = false;
  bool? _connected = false;

  String? _selfId = Global.profile.currentAccount?.address;
  Session? session;
  bool micOpen = true;
  bool volumeOpen = false;
  bool frontOpen = true;
  SmartAudioPlayer smartAudioPlayer = SmartAudioPlayer();
  int? startTime;
  int? endTime;
  Timer? _timer;
  String? sessionId;
  bool offline = false;
  bool isVisible = true;
  late WebSocketMessageListener webSocketMessageListener;


  @override
  void initState() {
    _invite = widget.arguments?["invite"];
    session = widget.arguments?["session"];
    sessionId = widget.arguments?["sessionId"];
    offline = session?.online == 0 || session?.online == null;
    Global.isCalling = true;
    super.initState();
    initWebRTC();
    Future.delayed(Duration(milliseconds: 100),(){
      startCall();
    });

    webSocketMessageListener = (message) async {

      if(message is Map){
        String msgId = message["data"];
        String msgStr = message["msg"];
        if(msgId.contains("_RTC_CALL")){
          if(msgStr.contains("offline")){
            setState(() {
              offline = true;
            });
          }
        }
      }


    };

    WebSocketManager.addMessageListener(webSocketMessageListener);
  }

  @override
  void dispose() {
    WebSocketManager.removeMessageListener(webSocketMessageListener);
    _rtcSignaling?.close();
    smartAudioPlayer.dispose();
    _timer?.cancel();
    Vibration.cancel();
    Global.isCalling = false;
    super.dispose();
  }

  Future<void> initWebRTC() async {
    _connect();
  }

  void setVisible(bool visible){
    setState(() {
      isVisible = visible;
    });
  }

  void exit(){
    Navigator.of(context).pop();
  }

  void cancel(){
    finishCall();
  }



  @override
  Widget build(BuildContext context) {
    return Visibility(
        visible: isVisible,
        child: Scaffold(
            body: WillPopScope(
                child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  color: ColorStyle.black.withAlpha(200),
                  child: Stack(
                    children: [

                      if(startTime != null) Positioned(
                          top: 100,
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Text(reckonTimestampToHMS(endTime! - startTime!),style: TextStyle(color: ColorStyle.white,fontSize: 14),textAlign: TextAlign.center,)
                      ),

                      // Positioned(
                      //     top: 50,
                      //     left: 15,
                      //     child: GestureDetector(
                      //       child: Icon(Icons.filter_none,color: ColorStyle.white,),
                      //       onTap: (){
                      //         setState(() {
                      //           isVisible = !isVisible;
                      //         });
                      //       },
                      //     )
                      // ),

                      Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          bottom: 200,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ClipRRect(
                                child: SessionAvatar(session,width: 80,height: 80),
                                borderRadius: BorderRadius.circular(5),
                              ),

                              Container(height: 15,),

                              Text(session?.name ?? "",style: TextStyle(fontSize: 18,color: ColorStyle.white),),

                              Container(height: 15,),


                            ],
                          )
                      ),

                      Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if(offline) Text(LanguageLocalizations.of(context).the_other_side_offline,style: TextStyle(fontSize: 18,color: ColorStyle.red),),
                            ],
                          )
                      ),



                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          margin: EdgeInsets.only(bottom: 30),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [

                              Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [


                                  if(_connected! || _invite!) GestureDetector(
                                    child: Column(
                                      children: [
                                        Container(
                                          child: Icon(micOpen ? Icons.mic : Icons.mic_off,color: ColorStyle.black,size: 40,),
                                          padding: EdgeInsets.all(15),
                                          decoration: BoxDecoration(
                                              color: micOpen ? ColorStyle.white : ColorStyle.white.withAlpha(100),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),
                                        Container(height: 10,),
                                        Text(micOpen ? LanguageLocalizations.of(context).microphone_open : LanguageLocalizations.of(context).microphone_off,style: TextStyle(color: ColorStyle.white,fontSize: 14),)
                                      ],
                                    ),
                                    onTap: (){
                                      setState(() {
                                        micOpen = !micOpen;
                                      });
                                      _rtcSignaling?.switchMicrophone(micOpen);
                                    },
                                  ),

                                  GestureDetector(
                                    child: Column(
                                      children: [
                                        Container(
                                          child: Icon(Icons.call_end,color: ColorStyle.white,size: 40,),
                                          padding: EdgeInsets.all(15),
                                          decoration: BoxDecoration(
                                              color: ColorStyle.red,
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),
                                        Container(height: 10,),
                                        Text(LanguageLocalizations.of(context).ring_off,style: TextStyle(color: ColorStyle.white),)
                                      ],
                                    ),
                                    onTap: () async {
                                      _rtcSignaling?.bye(sessionId!);
                                      _rtcSignaling?.close();
                                      await finishCall();
                                    },
                                  ),

                                  if(!_connected! && !_invite!) GestureDetector(
                                    child: Column(
                                      children: [
                                        Container(
                                            child: Icon(Icons.call,color: ColorStyle.white,size: 40,),
                                            padding: EdgeInsets.all(15),
                                            decoration: BoxDecoration(
                                                color: ColorStyle.green,
                                                borderRadius: BorderRadius.circular(100)
                                            )
                                        ),
                                        Container(height: 10,),
                                        Text(LanguageLocalizations.of(context).answer,style: TextStyle(color: ColorStyle.white,fontSize: 14),)
                                      ],
                                    ),
                                    onTap: (){
                                      _rtcSignaling?.accept(session!.contact!,"");
                                    },
                                  ),

                                  if(_connected! || _invite!) GestureDetector(
                                    child: Column(
                                      children: [
                                        Container(
                                          child: Icon(volumeOpen ? Icons.volume_up : Icons.volume_off,color: ColorStyle.black,size: 40,),
                                          padding: EdgeInsets.all(15),
                                          decoration: BoxDecoration(
                                              color: volumeOpen ? ColorStyle.white : ColorStyle.white.withAlpha(100),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),
                                        Container(height: 10,),
                                        Text(volumeOpen ? LanguageLocalizations.of(context).speaker_open : LanguageLocalizations.of(context).speaker_off,style: TextStyle(color: ColorStyle.white),)
                                      ],
                                    ),
                                    onTap: (){
                                      setState(() {
                                        volumeOpen = !volumeOpen;
                                        smartAudioPlayer.setVolume(volumeOpen ? 1.0 : 0.1);
                                        _rtcSignaling?.toggleSpeaker(volumeOpen);
                                      });
                                    },
                                  ),


                                ],
                              ),

                              Container(height: 30,),


                            ],
                          ),
                        ),
                      )

                    ],
                  ),
                ),
                onWillPop: () async{
                  return false;
                }
            )
        )
    );
  }



  // 创建联系
  void _connect() async {
    // 初始化信令
    if (_rtcSignaling == null) {
      _rtcSignaling = Signaling(context,1, session);;
      // 信令状态回调
      _rtcSignaling?.onCallStateChange = (sessionObject, SignalingState state) async {
        switch (state) {
          case SignalingState.CallStateNew:
            if(mounted){
              setState(() {
                _inCalling = true;
              });
            }
            break;
          case SignalingState.CallStateBye:
            await finishCall();
            break;
          case SignalingState.CallStateRinging:
            break;
          case SignalingState.CallStateInvite:
            break;
          case SignalingState.CallStateConnected:
            setState(() {
              startTime = DateTime.now().millisecondsSinceEpoch;
              endTime = DateTime.now().millisecondsSinceEpoch;
            });
            smartAudioPlayer.stop();
            Vibration.cancel();
            _connected = true;
            _timer = Timer.periodic(Duration(seconds: 1), (callback) {
              setState(() {
                endTime = DateTime.now().millisecondsSinceEpoch;
              });
            });
            break;
          case SignalingState.ConnectionOpen:
            break;
          case SignalingState.ConnectionClosed:
            break;
          case SignalingState.ConnectionError:
            break;
        }
      };
      // 更新房间人员列表
      _rtcSignaling?.onPeersUpdate = ((event) {
        setState(() {
          _selfId = event['self'];
          _peers = event['peers'];
        });
      });



      // socket 进行连接
      _rtcSignaling?.connect();


      if(_invite!){
        sessionId = await _rtcSignaling?.invite(session!.contact!,"",false);
      }else{
        Vibration.vibrate(
            pattern: [1500,800,1500, 800],
            repeat: 0
        );
      }
      smartAudioPlayer.playFromAsset("assets/call.mp3");
      smartAudioPlayer.setVolume(0.1);
    }
  }

  Future<void> startCall() async {
    if(offline){
      WebSocketManager.sendTextMessage(LanguageLocalizations.of(getCurrentContext()).have_call_invitation, session,save: false,msgType: 19);
    }
  }

  Future<void> finishCall() async {
    String text = "";

    if(startTime == null){
      text = LanguageLocalizations.of(getCurrentContext()).canceled;
    }else{
      text = LanguageLocalizations.of(getCurrentContext()).call_duration + ' ' + reckonTimestampToHMS(endTime! - startTime!);
    }
    Message message = Message();
    message.from = _invite! ? Global.profile.currentAccount?.address : session?.contact;
    message.to = _invite! ? session?.contact : Global.profile.currentAccount?.address ;
    message.cmd = 11;
    message.createTime = DateTime.now().millisecondsSinceEpoch;
    message.msgType = 19;
    message.chatType = session?.type;
    message.groupId = session?.chatId?.toString();
    message.chatId = session?.chatId;
    message.content = text;
    message.status = 4;
    message.msgId = Uuid().v1();
    message.avatar = _invite! ? (Global.profile.currentAccount?.avatar ?? Global.profile.currentAccount?.avatar) : session?.avatar;
    // message.avatarBytes = _invite! ? Global.profile.currentAccount?.avatarBytes : session?.avatarBytes;
    message.extras["chatId"] = session?.chatId;
    session?.time = DateTime.now().millisecondsSinceEpoch;
    session?.setLastMessage(message, getCurrentContext());
    session?.event = 1;
    await DBManager.saveSessionObject(session!);
    await DBManager.saveMessageObject(message,read: 1);
    WebSocketManager.sendSessionNotification(session);
    WebSocketManager.sendMessageNotification(message);
    if(offline){
      WebSocketManager.sendTextMessage(text, session,save: false,msgType: 19);
    }
    if(mounted){
      setState(() {
        _inCalling = false;
      });
    }

    try{
      CallManager.closeVoiceCall();
    }catch(e){
      Navigator.of(context).pop();
    }

  }





}
