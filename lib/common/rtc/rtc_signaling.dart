import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/models/message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:uuid/uuid.dart';


import '../../models/session.dart';
import '../websocket_manager.dart';


// 信令状态
enum SignalingState {
  CallStateNew,
  CallStateRinging,
  CallStateInvite,
  CallStateConnected,
  CallStateBye,
  ConnectionOpen,
  ConnectionClosed,
  ConnectionError,
}

/*
 * callbacks for Signaling API.
 */

// 信令状态的回调
typedef void SignalingStateCallback(SignalingState state);
// 媒体流的状态回调
typedef void StreamStateCallback(MediaStream stream);
// 对方进入房价回调
typedef void OtherEventCallback(dynamic event);

class RTCSignaling {
  final String? _selfId = Global.profile.currentAccount?.address;

  String? _sessionId;

  final int? _callType;
  final Session? session;

  RTCSignaling(this._callType,this.displayName,this.session);

  final String displayName;

  Map<String, RTCPeerConnection> _peerConnections = new Map<String, RTCPeerConnection>();

  MediaStream? _localStream;
  List<MediaStream>? _remoteStreams;
  SignalingStateCallback? onStateChange;
  StreamStateCallback? onLocalStream;
  StreamStateCallback? onAddRemoteStream;
  StreamStateCallback? onRemoveRemoteStream;
  OtherEventCallback? onPeersUpdate;
  JsonDecoder decoder = new JsonDecoder();
  List<String?> peerIdList = [];
  Message? offer;
  bool isAccept = false;
  dynamic answerData = {};
  String get sdpSemantics => 'unified-plan';


  late WebSocketMessageListener webSocketMessageListener;

  /*
  * ice turn、stun 服务器 配置
  * */
  Map<String, dynamic> _iceServers = {
    'iceServers': [
      // {
      //   "urls": "stun:stun.l.google.com:19302",
      // },
      {
        'url': 'turn:wallet.aetworld.cc:3478',
        'username': 'admin',
        'credential': 'yExeynpBgcYSEVmpUrhNbH'
      },

    ],
  };

  /*
  * DTLS 是否开启
  * */
  final Map<String, dynamic> _config = {
    'mandatory': {},
    'optional': [
      {'DtlsSrtpKeyAgreement': true},
    ],
  };

  /*
  * 音视频约束
  * */
  final Map<String, dynamic> _constraints = {
    // 'mandatory': {
    //   'OfferToReceiveAudio': false,
    //   'OfferToReceiveVideo': false,
    // },
    // 'optional': [],
  };


  /*
  * socket 连接
  * */
  void connect() async {
    try {

      print('RTCSignaling 连接成功');
      if (this.onStateChange != null) {
        this.onStateChange!(SignalingState.ConnectionOpen);
      }

      webSocketMessageListener = (message) async {
        if(message is Message){
          switch(message.msgType){
            case 17:
            case 18:
              onMessage(message);
              break;
          }
        }
      };
      WebSocketManager.addMessageListener(webSocketMessageListener);

      // _channel?.stream.listen((message) {
      //   print('receive $message');
      //
      //   onMessage(message);
      // }).onDone(() {
      //   print('Closed by server!');
      //
      //   if (this.onStateChange != null) {
      //     this.onStateChange!(SignalingState.ConnectionClosed);
      //   }
      // });

      /*
      * 连接socket注册自己
      * */
      // _send('new', {
      //   'name': displayName,
      //   'id': _selfId,
      //   'user_agent': 'flutter-webrtc + ${Platform.operatingSystem}'
      // });
    } catch (e) {
      print(e.toString());
      if (this.onStateChange != null) {
        this.onStateChange!(SignalingState.ConnectionError);
      }
    }
  }

  /*
  * 创建本地媒体流
  * */
  Future<MediaStream> createStream() async {
    final Map<String, dynamic> mediaConstraints = {
      'audio': true,
      'video': _callType == 2,
      // 'video': {
      //   'mandatory': {
      //     'minWidth':
      //     '640', // Provide your own width, height and frame rate here
      //     'minHeight': '480',
      //     'minFrameRate': '30',
      //   },
      //   'facingMode': 'user',
      //   'optional': [],
      // }
    };
    MediaStream stream = await navigator.mediaDevices.getUserMedia(mediaConstraints);
    if (this.onLocalStream != null) {
      this.onLocalStream!(stream);
    }
    return stream;
  }

  void accept(){
    if(_peerConnections.isEmpty)return;
    isAccept = true;
    _initAnswer(answerData["pc"],answerData["description"],answerData["id"]);
    if (this.onStateChange != null) {
      this.onStateChange!(SignalingState.CallStateConnected);
    }
  }

  /*
  * 关闭本地媒体，断开socket
  * */
  close() {
    if (_localStream != null) {
      _localStream?.dispose();
      _localStream = null;
    }

    WebSocketManager.removeMessageListener(webSocketMessageListener);
    _peerConnections.forEach((key, pc) {
      pc.close();
    });

  }

  /*
  * 切换前后摄像头
  * */
  void switchCamera() {
    if (_localStream != null) {
      _localStream?.getVideoTracks()[0].switchCamera();
    }
  }

  /*
  * 麦克风开关
  * */
  void switchMicrophone(bool enable) {
    if (_localStream != null) {
      _localStream?.getAudioTracks()[0].enabled = enable;
    }
  }

  /*
  * 摄像头开关
  * */
  void toggleCamera(bool enable) {
    if (_localStream != null) {
      _localStream?.getVideoTracks()[0].enabled = enable;
    }
  }

  /*
  * 切换扬声器
  * */
  void toggleSpeaker(bool enable) {
    if (_localStream != null) {
      _localStream?.getAudioTracks()[0].enableSpeakerphone(enable);
    }
  }

  /*
  * 切换扬声器
  * */
  RTCPeerConnection? getRTCPeerConnection() {
    var _peerConnection = _peerConnections[0];
    return _peerConnection;
  }

  /*
  * 邀请对方进行会话
  * */
  void invite(String peer_id) {
    this._sessionId = '$_selfId-$peer_id}';
    peerIdList.add(peer_id);
    if (this.onStateChange != null) {
      this.onStateChange!(SignalingState.CallStateNew);
    }

    /*
    * 创建一个peerconnection
    * */
    _createPeerConnection(peer_id).then((pc) {
      _peerConnections[peer_id] = pc;
      _createOffer(peer_id, pc);
    });
  }

  /*
  * 收到消息处理逻辑
  * */
  void onMessage(Message message) async {

    var data = message.extras["data"];
    print("onMessage");
    print(message.extras["type"]);


    switch (message.extras["type"].toString()) {
    /*
      * 新成员加入刷新界面
      * */
      case 'peers':
        List<dynamic> peers = data;
        if (this.onPeersUpdate != null) {
          Map<String, dynamic> event = Map<String, dynamic>();
          event['self'] = _selfId;
          event['peers'] = peers;
          this.onPeersUpdate!(event);
        }
        break;

    /*
      * 获取远端的offer
      * */
      case 'offer':
        String id = data['from'];
        print('RTCSignaling offer from $id ');
        var description = data['description'];
        var sessionId = data['session_id'];
        this._sessionId = sessionId;

        if (this.onStateChange != null) {
          this.onStateChange!(SignalingState.CallStateNew);
        }
        /*
          * 收到远端offer后 创建本地的peerconnection
          * 之后设置远端的媒体信息,并向对端发送answer进行应答
          * */
        _createPeerConnection(id).then((pc) async {
          _peerConnections[id] = pc;
          await pc.setRemoteDescription(RTCSessionDescription(description['sdp'], description['type']));
          if(isAccept){
            _createAnswer(id, pc);
          }else{
            answerData["pc"] = pc;
            answerData["description"] = description;
            answerData["id"] = id;
          }
        });
        break;

    /*
      * 收到对端 answer
      * */
      case 'answer':
        isAccept = true;

        String id = data['from'];
        print('RTCSignaling answer from $id ');
        Map description = data['description'];
        print("${_peerConnections.length}");
        RTCPeerConnection? pc = _peerConnections[id];




        if (pc != null) {
          print("给peerconnection设置remote媒体信息");
          // 给peerconnection设置remote媒体信息
          await pc.setRemoteDescription(RTCSessionDescription(description['sdp'], description['type']));
        }else{
          print('answer from $id is null');
        }
        if (this.onStateChange != null) {
          this.onStateChange!(SignalingState.CallStateConnected);
        }
        break;
    /*
      * 收到远端的候选者，并添加给候选者
      * */
      case 'candidate':
        String id = data['from'];
        print('RTCSignaling candidate from $id ');
        Map candidateMap = data['candidate'];
        RTCPeerConnection? pc = _peerConnections[id];

        if (pc != null) {
          print('RTCSignaling candidate RTCIceCandidate');
          RTCIceCandidate candidate = new RTCIceCandidate(
              candidateMap['candidate'],
              candidateMap['sdpMid'],
              candidateMap['sdpMLineIndex']);
          pc.addCandidate(candidate);
        }
        break;

    /*
      * 对方离开，断开连接
      * */
      case 'leave':
        {
          var id = data;
          _peerConnections.remove(id);
          if (_localStream != null) {
            _localStream?.dispose();
            _localStream = null;
          }

          RTCPeerConnection? pc = _peerConnections[id];
          if (pc != null) {
            pc.close();
            _peerConnections.remove(id);
          }
          this._sessionId = null;
          if (this.onStateChange != null) {
            this.onStateChange!(SignalingState.CallStateBye);
          }
        }
        break;

      case 'bye':
        {
          var to = data['to'];

          if (_localStream != null) {
            _localStream?.dispose();
            _localStream = null;
          }

          RTCPeerConnection? pc = _peerConnections[to];
          if (pc != null) {
            pc.close();
            _peerConnections.remove(to);
          }

          this._sessionId = null;
          if (this.onStateChange != null) {
            this.onStateChange!(SignalingState.CallStateBye);
          }
        }
        break;

      case 'keepalive':
        {
          print('keepaive');
        }
        break;
    }
  }

  /*
  * 结束会话
  * */
  void bye() {
    _send('bye', {
      'session_id': this._sessionId,
      'from': this._selfId,
    });
  }

  /*
  * 创建peerconnection
  * */
  Future<RTCPeerConnection> _createPeerConnection(id) async {
    //获取本地媒体 并赋值给peerconnection

    _localStream = await createStream();
    _localStream?.getAudioTracks()[0].enableSpeakerphone(false);
    RTCPeerConnection pc = await createPeerConnection({
      ..._iceServers,
    }, _config);
    _localStream?.getTracks().forEach((track) {
      pc.addTrack(track, _localStream!);
    });


    /*
    * 获取远端的媒体流
    * */
    pc.onAddStream = (stream) {
      print("获取远端的媒体流");
      if (this.onAddRemoteStream != null) this.onAddRemoteStream!(stream);
    };

    /*
    * 移除远端的媒体流
    * */
    pc.onRemoveStream = (stream) {
      print("移除远端的媒体流");
      if (this.onRemoveRemoteStream != null) this.onRemoveRemoteStream!(stream);
      _remoteStreams!.removeWhere((it) {
        return (it.id == stream.id);
      });
    };


    /*
    * 获取候选者
    * */
    pc?.onIceCandidate = (candidate) {
      print('获取候选者');
      /*
      * 获取候选者后，向对方发送候选者
      * */
      _send('candidate', {
        'to': id,
        'candidate': {
          'sdpMLineIndex': candidate.sdpMLineIndex,
          'sdpMid': candidate.sdpMid,
          'candidate': candidate.candidate,
        },
        'session_id': this._sessionId,
      });
    };

    pc?.onIceConnectionState = (state) {};




    return pc;
  }


  void _initAnswer(RTCPeerConnection pc,dynamic description,String id){
    pc.setRemoteDescription(RTCSessionDescription(description['sdp'], description['type']));
    _createAnswer(id, pc);
  }

  /*
  * 创建offer
  * */
  _createOffer(String id, RTCPeerConnection pc) async {
    try {
      RTCSessionDescription s = await pc.createOffer(_constraints);
      pc.setLocalDescription(_fixSdp(s));
      //向远端发送自己的媒体信息
      _send('offer', {
        'to': id,
        'description': {'sdp': s.sdp, 'type': s.type},
        'session_id': this._sessionId,
      });
    } catch (e) {
      print(e.toString());
    }
  }

  /*
  * 创建answer
  * */
  _createAnswer(String id, RTCPeerConnection pc) async {
    try {
      RTCSessionDescription s = await pc.createAnswer(_constraints);
      pc.setLocalDescription(_fixSdp(s));
      /*
      * 回复answer
      * */
      _send('answer', {
        'to': id,
        'description': {'sdp': s.sdp, 'type': s.type},
        'session_id': this._sessionId,
      });
    } catch (e) {
      print(e.toString());
    }
  }


  RTCSessionDescription _fixSdp(RTCSessionDescription s) {
    var sdp = s.sdp;
    s.sdp =
        sdp!.replaceAll('profile-level-id=640c1f', 'profile-level-id=42e032');
    return s;
  }

  /*
  * 消息发送
  * */
  void _send(event, data) {
    Message msg = Message();
    msg.cmd = 11;
    switch(_callType){
      case 1:
        msg.msgType = 17;
        break;
      case 2:
        msg.msgType = 18;
        break;
      case 3:
        break;
    }

    data["from"] = Global.profile.currentAccount?.address;
    msg.from = Global.profile.currentAccount?.address;
    msg.to = session?.contact;
    msg.extras["chatId"] = session?.chatId;
    msg.extras["type"] = event;
    msg.extras["callType"] = _callType;
    msg.extras["data"] = data;
    msg.chatId = session?.chatId;
    msg.chatType = 2;
    msg.msgId = Uuid().v1() + "_RTC_CALL";
    WebSocketManager.sendMessage(msg);
    print('_send: ' + jsonEncode(msg));
  }
}
