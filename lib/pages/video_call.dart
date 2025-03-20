import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:FlutterProject/common/global.dart';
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

class VideoCallScreen extends StatefulWidget {

  final Map? arguments;
  _VideoCallPageState? _videoCallPageState;

  VideoCallScreen({
    Key? key,
    @required this.arguments,
  }) : super(key: key);


  @override
  _VideoCallPageState createState() => _videoCallPageState = _VideoCallPageState();

  void setVisible(bool visible){
    _videoCallPageState?.setVisible(visible);
  }

  void dispose(){
    // _videoCallPageState?.exit();
  }

  void cancel(){
    _videoCallPageState?.cancel();
  }

}

class _VideoCallPageState extends State<VideoCallScreen> with RouteAware {

  // rtc 信令对象
  Signaling? _rtcSignaling;

  // 本地设备名称
  String _displayName = '${Platform.localeName.substring(0, 2)} + ( ${Platform.operatingSystem} )';
  // 房间内的
  List<dynamic>? _peers;

  RTCVideoRenderer _localRenderer = RTCVideoRenderer();
  RTCVideoRenderer _remoteRenderer = RTCVideoRenderer();
  double _localRendererLeft = 0;
  double _localRendererTop = 0;
  double _localRendererRight = 0;
  double _localRendererBottom = 0;
  bool? _inCalling;
  bool? _invite = false;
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
  SmartAudioPlayer smartAudioPlayer = SmartAudioPlayer();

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
    _localRenderer.dispose();
    _remoteRenderer.dispose();
    _rtcSignaling?.close();
    smartAudioPlayer.dispose();
    _timer?.cancel();
    widget.dispose();
    Global.isCalling = false;
    Vibration.cancel();
    super.dispose();
  }

  Future<void> initWebRTC() async {
    await _localRenderer.initialize();
    await _remoteRenderer.initialize();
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



                      Positioned(
                          left: _localRendererLeft,
                          top: _localRendererTop,
                          right: _localRendererRight,
                          bottom: _localRendererBottom,
                          child: RTCVideoView(_remoteRenderer,
                            objectFit:RTCVideoViewObjectFit.RTCVideoViewObjectFitCover ,
                            mirror: true,
                          )
                      ),

                      // Positioned(
                      //     top: 50,
                      //     right: 15,
                      //     child: GestureDetector(
                      //       child: Icon(Icons.filter_none,color: ColorStyle.white,),
                      //       onTap: (){
                      //         setState(() {
                      //           isVisible = !isVisible;
                      //         });
                      //       },
                      //     )
                      // ),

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


                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          width: 121,
                          height: 200,
                          child: RTCVideoView(_localRenderer,
                            objectFit:RTCVideoViewObjectFit.RTCVideoViewObjectFitCover ,
                            mirror: true,
                          ),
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
                                      _rtcSignaling?.switchMicrophone(micOpen);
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
                                        _rtcSignaling?.toggleSpeaker(volumeOpen);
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
                                        _rtcSignaling?.toggleCamera(cameraOpen);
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
    String text = "";
    if(startTime == null){
      text = LanguageLocalizations.of(getCurrentContext()).canceled;
    }else{
      text = LanguageLocalizations.of(getCurrentContext()).video_duration + ' ' + reckonTimestampToHMS(endTime! - startTime!);
    }
    Message message = Message();
    message.from = _invite! ? Global.profile.currentAccount?.address : session?.contact;
    message.to = _invite! ? session?.contact : Global.profile.currentAccount?.address ;
    message.cmd = 11;
    message.createTime = DateTime.now().millisecondsSinceEpoch;
    message.msgType = 20;
    message.chatType = session?.type;
    message.groupId = session?.chatId?.toString();
    message.chatId = session?.chatId;
    message.status = 4;
    message.msgId = Uuid().v1();
    message.avatar = _invite! ? Global.profile.currentAccount?.avatar : session?.avatar;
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
        _localRenderer.srcObject = null;
        _remoteRenderer.srcObject = null;
        _inCalling = false;
      });
    }

    try{
      CallManager.closeVideoCall();
    }catch(e){
      Navigator.of(context).pop();
    }
  }



  // 创建联系
  void _connect() async {
    // 初始化信令
    if (_rtcSignaling == null) {
      _rtcSignaling = Signaling(context,2, session);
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
            // await finishCall();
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

      // 设置本地媒体
      _rtcSignaling?.onLocalStream = ((stream) {
        setState(() {
          _localRenderer.srcObject = stream;
        });
      });

      // 设置远端媒体
      _rtcSignaling?.onAddRemoteStream = ((sessionObject,stream) {

        setState(() {
          _remoteRenderer.srcObject = stream;
        });
      });

      // 移除远端媒体
      _rtcSignaling?.onRemoveRemoteStream = ((sessionObject,stream) {
        setState(() {
          _remoteRenderer.srcObject = null;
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

  // 邀请对方
  _invitePeer(peerId) async {

  }

  // 挂断
  _hangUp() {
    if (_rtcSignaling != null) {
      // _rtcSignaling?.bye();
    }
  }



}
