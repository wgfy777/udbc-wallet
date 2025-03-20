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

class VideoCallAgoraScreen extends StatefulWidget {

  final Map? arguments;
  _VideoCallAgoraPageState? _videoCallAgoraPageState;

  VideoCallAgoraScreen({
    Key? key,
    @required this.arguments,
  }) : super(key: key);


  @override
  _VideoCallAgoraPageState createState(){
    _videoCallAgoraPageState = _VideoCallAgoraPageState();
    return _videoCallAgoraPageState!;
  }

  void setVisible(bool visible){
    _videoCallAgoraPageState?.setVisible(visible);
  }

  void dispose(){
    // _videoCallPageState?.exit();
  }

  void cancel(){
    logPrint("cancel");
    logPrint("${_videoCallAgoraPageState == null}");
    _videoCallAgoraPageState?.cancel();
  }

}

class _VideoCallAgoraPageState extends State<VideoCallAgoraScreen> {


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
  bool _remoteVideoOpen = true;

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
    await [Permission.microphone, Permission.camera].request();

    //create the engine
    _engine = createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(
      appId: Global.agoraAppId,
      channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
    ));

    _engine.registerEventHandler(
      RtcEngineEventHandler(
        onError: (ErrorCodeType err, String msg){
          print("onError user ${err.value()} joined");
        },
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
          print("remote offline $remoteUid left channel");
          setState(() {
            _remoteUid = null;
          });
        },
        onTokenPrivilegeWillExpire: (RtcConnection connection, String token) {
          print('[onTokenPrivilegeWillExpire] connection: ${connection.toJson()}, token: $token');
        },
        onRemoteVideoStateChanged: (RtcConnection connection,
            int remoteUid,
            RemoteVideoState state,
            RemoteVideoStateReason reason,
            int elapsed){
          switch(state){
            case RemoteVideoState.remoteVideoStateStopped:
              setState(() {
                _remoteVideoOpen = false;
              });
              break;
            case RemoteVideoState.remoteVideoStateDecoding:
              setState(() {
                _remoteVideoOpen = true;
              });
              break;
            case RemoteVideoState.remoteVideoStateStarting:
              break;
            case RemoteVideoState.remoteVideoStateFrozen:
              break;
            case RemoteVideoState.remoteVideoStateFailed:
              break;
          }
          print("remote video stats $state left channel");
        },
        onLeaveChannel: (RtcConnection connection, RtcStats stats){
          print("remote leave left channel");
          if(finish == false){
            finishCall();
          }
        }
      ),
    );


    await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    await _engine.enableVideo();
    await _engine.startPreview();

    setState(() {
      _localUserJoined = true;
    });

    await getToken();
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
        options: ChannelMediaOptions(
          channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
          clientRoleType: ClientRoleType.clientRoleBroadcaster
        ),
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



                      Positioned(
                          left: _localRendererLeft,
                          top: _localRendererTop,
                          right: _localRendererRight,
                          bottom: _localRendererBottom,
                          child: _remoteVideo()
                      ),



                      if(startTime != null) Positioned(
                          top: 100,
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Text(reckonTimestampToHMS(endTime! - startTime!),style: TextStyle(color: ColorStyle.white),textAlign: TextAlign.center,)
                      ),



                      if(!_connected!)Positioned(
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

                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          color: ColorStyle.black,
                          width: 121,
                          height: 200,
                          child: _localUserJoined && cameraOpen
                              ? AgoraVideoView(
                            controller: VideoViewController(
                              rtcEngine: _engine,
                              canvas: const VideoCanvas(uid: 0),
                            ),
                          )
                              : Container(),
                        ),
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


                                  GestureDetector(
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
                                        Text(volumeOpen ? LanguageLocalizations.of(context).speaker_open : LanguageLocalizations.of(context).speaker_off,style: TextStyle(color: ColorStyle.white,fontSize: 14),)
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

                                  GestureDetector(
                                    child: Column(
                                      children: [
                                        Container(
                                          child: Icon(cameraOpen ? Icons.photo_camera_outlined : Icons.no_photography_outlined,color: ColorStyle.black,size: 40,),
                                          padding: EdgeInsets.all(15),
                                          decoration: BoxDecoration(
                                              color: cameraOpen ? ColorStyle.white : ColorStyle.white.withAlpha(100),
                                              borderRadius: BorderRadius.circular(100)
                                          ),
                                        ),
                                        Container(height: 10,),
                                        Text(cameraOpen ? LanguageLocalizations.of(context).camera_open : LanguageLocalizations.of(context).camera_off,style: TextStyle(color: ColorStyle.white,fontSize: 14),)
                                      ],
                                    ),
                                    onTap: (){
                                      setState(() {
                                        cameraOpen = !cameraOpen;
                                        _engine.enableLocalVideo(cameraOpen);
                                        // _rtcSignaling?.toggleCamera(cameraOpen);
                                      });
                                    },
                                  ),


                                ],
                              ),

                              Container(height: 30,),

                              Row(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [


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
                                        Text(LanguageLocalizations.of(context).ring_off,style: TextStyle(color: ColorStyle.white,fontSize: 14),)
                                      ],
                                    ),
                                    onTap: () async {
                                      // _rtcSignaling?.bye(sessionId!);
                                      // _rtcSignaling?.close();
                                      sendCall(type: "bye");
                                      await finishCall();
                                    },
                                  ),


                                  if(!_connected! && !_invite) GestureDetector(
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


                                ],
                              ),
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
      WebSocketManager.sendTextMessage(LanguageLocalizations.of(context).have_call_invitation, session,save: false,msgType: 20);
    }
  }

  Future<void> finishCall() async {
    if(finish){
      CallManager.closeVideoCall();
      return;
    }
    finish = true;
    print("finishCall");
    await _dispose();
    String text = "";
    if(startTime == null){
      text = LanguageLocalizations.of(getCurrentContext()).canceled;
    }else{
      text = LanguageLocalizations.of(getCurrentContext()).video_duration + ' ' + reckonTimestampToHMS(endTime! - startTime!);
    }
    Message message = Message();
    message.from = _invite ? Global.profile.currentAccount?.address : session?.contact;
    message.to = _invite ? session?.contact : Global.profile.currentAccount?.address ;
    message.cmd = 11;
    message.createTime = DateTime.now().millisecondsSinceEpoch;
    message.msgType = 20;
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
      WebSocketManager.sendTextMessage(text, session,save: false,msgType: 20);
    }
    if(mounted){
      setState(() {
        _inCalling = false;
      });
    }

    try{
      CallManager.closeVideoCall();
    }catch(e){
      if(mounted){
        Navigator.of(context).pop();
      }
    }
  }


// Display remote user's video
  Widget _remoteVideo() {
    if (_remoteUid != null && _remoteVideoOpen) {
      return Container(
        child: AgoraVideoView(
          controller: VideoViewController.remote(
            rtcEngine: _engine,
            canvas: VideoCanvas(uid: _remoteUid),
            connection:RtcConnection(channelId: channel),
          ),
        ),
      );
    } else {
      return Container();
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
        // uid = 3;
        // token = "007eJxTYDjfYXQn4hK3Uu/BgKwlE/O3nPvB8WZaXvKbG8/O/e+ptk9WYDBLTkxNMk00NDQ0NjSxTEmyTDEyNjFOMrM0SzUzTjW1iA7XThPgY2AomG2zhZEBAkF8LobkjMS8vNSceGNjRgZjAOdRIok=";
        // channel = "channel_33";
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
    msg.extras["callType"] = 2;
    msg.extras["token"] = token;
    msg.extras["channel"] = channel;
    msg.extras["uid"] = uid;
    msg.extras["sessionId"] = "";
    msg.chatId = session?.chatId;
    msg.chatType = 2;
    msg.msgId = Uuid().v1() + "_RTC_CALL";
    WebSocketManager.sendMessage(msg);
    print('_send: ' + jsonEncode(msg));
  }


}
