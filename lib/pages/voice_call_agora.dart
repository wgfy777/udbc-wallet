import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:FlutterProject/common/api.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/message_manager.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:FlutterProject/common/widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:uuid/uuid.dart';
import 'package:vibration/vibration.dart';

import '../common/call_manager.dart';
import '../common/db_manager.dart';
import '../common/func.dart';
import '../common/rtc/signaling.dart';
import '../common/websocket_manager.dart';
import '../i10n/localization_intl.dart';
import '../models/message.dart';
import '../models/session.dart';
import '../states/profile_change_notifier.dart';
import '../widgets/smart_audio_player.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceCallAgoraScreen extends StatefulWidget {

  final Map? arguments;
  _VoiceCallAgoraPageState? _callAgoraPageState;

  VoiceCallAgoraScreen({
    Key? key,
    @required this.arguments,
  }) : super(key: key);


  @override
  _VoiceCallAgoraPageState createState(){
    _callAgoraPageState = _VoiceCallAgoraPageState();
    return _callAgoraPageState!;
  }

  void setVisible(bool visible){
    _callAgoraPageState?.setVisible(visible);
  }

  void dispose(){
    // _videoCallPageState?.exit();
  }

  void cancel(){
    logPrint("cancel");
    logPrint("${_callAgoraPageState == null}");
    _callAgoraPageState?.cancel();
  }

}

class _VoiceCallAgoraPageState extends State<VoiceCallAgoraScreen> {


  // 本地设备名称
  String _displayName = '${Platform.localeName.substring(0, 2)} + ( ${Platform.operatingSystem} )';
  // 房间内的
  List<dynamic>? _peers;

  double _localRendererLeft = 0;
  double _localRendererTop = 0;
  double _localRendererRight = 0;
  double _localRendererBottom = 0;
  bool? _inCalling;
  bool _invite = false;
  bool? _connected = false;
  bool offline = false;

  String? _selfId = Global.profile.currentAccount?.address;
  Session? session;
  bool micOpen = true;
  bool volumeOpen = false;
  bool cameraOpen = true;
  bool frontOpen = true;
  int? startTime;
  int? endTime;
  Timer? _timer;
  String? sessionId;
  bool isVisible = true;
  bool finish = false;
  SmartAudioPlayer smartAudioPlayer = SmartAudioPlayer();

  String? token;
  String? channel;
  int? uid;

  int? _remoteUid;
  bool _localUserJoined = false;
  late RtcEngine _engine;

  late WebSocketMessageListener webSocketMessageListener;


  @override
  void initState() {
    _invite = widget.arguments?["invite"];
    session = widget.arguments?["session"];
    sessionId = widget.arguments?["sessionId"];
    offline = session?.online == 0 || session?.online == null;
    print(jsonEncode(session));
    Global.isCalling = true;
    super.initState();
    initAgora();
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
    smartAudioPlayer.dispose();
    _timer?.cancel();
    widget.dispose();
    finishCall();
    Global.isCalling = false;
    Vibration.cancel();
    super.dispose();
  }

  Future<void> initAgora() async {
    // retrieve permissions
    await [Permission.microphone].request();

    //create the engine
    _engine = createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(
      appId: Global.agoraAppId,
      channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
    ));

    _engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
          print("local user ${connection.localUid} joined");
          // setState(() {
          //   _localUserJoined = true;
          // });
        },
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          print("remote user $remoteUid joined");
          setState(() {
            _remoteUid = remoteUid;
            _connected = true;
            startTime = DateTime.now().millisecondsSinceEpoch;
            endTime = DateTime.now().millisecondsSinceEpoch;
            offline = false;
          });
          _engine.setEnableSpeakerphone(volumeOpen);
          smartAudioPlayer.stop();
          Vibration.cancel();
          _timer = Timer.periodic(Duration(seconds: 1), (callback) {
            setState(() {
              endTime = DateTime.now().millisecondsSinceEpoch;
            });
          });
        },
        onUserOffline: (RtcConnection connection, int remoteUid,
            UserOfflineReasonType reason) {
          print("remote user $remoteUid left channel");
          setState(() {
            _remoteUid = null;
          });
        },
        onTokenPrivilegeWillExpire: (RtcConnection connection, String token) {
          print(
              '[onTokenPrivilegeWillExpire] connection: ${connection.toJson()}, token: $token');
        },
        onLeaveChannel: (RtcConnection connection, RtcStats stats){
          print("remote leave left channel");
          if(finish == false){
            finishCall();
          }
        },
      ),
    );

    await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    // await _engine.enableVideo();
    // if(volumeOpen){
    //   await _engine.enableAudioSpectrumMonitor();
    // }else{
    //   await _engine.disableAudioSpectrumMonitor();
    // }
    // await _engine.startPreview();

    await getToken();

    setState(() {
      _localUserJoined = true;
    });

    if(_invite){
      await _joinChannel();
      sendCall();
    }else{
      Vibration.vibrate(
          pattern: [1500,800,1500, 800],
          repeat: 0
      );
    }
    smartAudioPlayer.playFromAsset("assets/call.mp3");
    smartAudioPlayer.setVolume(0.1);

  }


  Future<void> _joinChannel() async {
    try{
      await _engine.joinChannel(
        token: token ?? "",
        channelId: channel ?? "",
        uid: uid ?? DateTime.now().millisecondsSinceEpoch,
        options: ChannelMediaOptions(),
      );
      if(!_invite){
        setState(() {
          _connected = true;
        });
      }
    }catch(e){
      print(e);
      if(e is AgoraRtcException){
        await _dispose();
        Future.delayed(Duration(milliseconds: 250),(){
          initAgora();
        });
      }
    }
  }

  Future<void> _dispose() async {
    await _engine.leaveChannel();
    await _engine.release();
    print("_dispose");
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
    print("cancel");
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
                          child: Text(reckonTimestampToHMS(endTime! - startTime!),style: TextStyle(color: ColorStyle.white),textAlign: TextAlign.center,)
                      ),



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
                            ],
                          )
                      ),

                      // Positioned(
                      //     top: 0,
                      //     left: 0,
                      //     right: 0,
                      //     bottom: 0,
                      //     child: Column(
                      //       mainAxisAlignment: MainAxisAlignment.center,
                      //       children: [
                      //         if(offline) Text(LanguageLocalizations.of(context).the_other_side_offline,style: TextStyle(fontSize: 18,color: ColorStyle.red),),
                      //       ],
                      //     )
                      // ),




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
                                      if(micOpen){
                                        _engine.enableAudio();
                                      }else{
                                        _engine.disableAudio();
                                      }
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
                                      sendCall(type: "bye");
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
                                                color: token == null ? ColorStyle.subTextColor : ColorStyle.green,
                                                borderRadius: BorderRadius.circular(100)
                                            )
                                        ),
                                        Container(height: 10,),
                                        Text(LanguageLocalizations.of(context).answer,style: TextStyle(color: ColorStyle.white,fontSize: 14),)
                                      ],
                                    ),
                                    onTap: (){
                                      if(token != null){
                                        _joinChannel();
                                      }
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
                                        _engine.setEnableSpeakerphone(volumeOpen);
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


  Future<void> startCall() async {
    if(offline){
      WebSocketManager.sendTextMessage(LanguageLocalizations.of(context).have_call_invitation, session,save: false,msgType: 19);
    }
  }

  Future<void> finishCall() async {
    if(finish){
      CallManager.closeVoiceCall();
      return;
    }
    finish = true;
    print("finishCall");
    await _dispose();
    String text = "";
    if(startTime == null){
      text = LanguageLocalizations.of(getCurrentContext()).canceled;
    }else{
      text = LanguageLocalizations.of(getCurrentContext()).call_duration + ' ' + reckonTimestampToHMS(endTime! - startTime!);
    }
    Message message = Message();
    message.from = _invite ? Global.profile.currentAccount?.address : session?.contact;
    message.to = _invite ? session?.contact : Global.profile.currentAccount?.address ;
    message.cmd = 11;
    message.createTime = DateTime.now().millisecondsSinceEpoch;
    message.msgType = 19;
    message.chatType = session?.type;
    message.groupId = session?.chatId?.toString();
    message.chatId = session?.chatId;
    message.status = 4;
    message.msgId = Uuid().v1();
    message.avatar = _invite ? Global.profile.currentAccount?.avatar : session?.avatar;
    // message.avatarBytes = _invite! ? Global.profile.currentAccount?.avatarBytes : session?.avatarBytes;
    message.content = text;
    message.extras["chatId"] = session?.chatId;
    session?.time = DateTime.now().millisecondsSinceEpoch;
    session?.event = 1;
    session?.setLastMessage(message, getCurrentContext());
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
      if(mounted){
        Navigator.of(context).pop();
      }
    }
  }




  Future<void> getToken() async {
    try{
      // setState(() {
      //   token = Global.agoraToken;
      //   channel = Global.agoraChannelId;
      // });
      var result = await Api().chatAgoraToken(Global.profile.currentAccount?.getAddress(), session?.chatId);
      setState(() {
        uid = result["uid"];
        token = result["token"];
        channel = result["channel"].toString();
      });
    }catch(e){

    }
  }




  void sendCall({String type = "offer"}) {
    Message msg = Message();
    msg.cmd = 11;
    msg.msgType = 18;
    msg.from = Global.profile.currentAccount?.address;
    msg.to = session?.contact;
    msg.extras["chatId"] = session?.chatId;
    msg.extras["type"] = type;
    msg.extras["callType"] = 1;
    msg.extras["token"] = token;
    msg.extras["channel"] = channel;
    msg.extras["sessionId"] = "";
    msg.chatId = session?.chatId;
    msg.chatType = 2;
    msg.msgId = Uuid().v1() + "_RTC_CALL";
    WebSocketManager.sendMessage(msg);
    print('_send: ' + jsonEncode(msg));
  }


}
