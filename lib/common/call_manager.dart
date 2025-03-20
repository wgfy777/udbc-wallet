

import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/pages/video_call.dart';
import 'package:FlutterProject/pages/voice_call.dart';
import 'package:flutter/cupertino.dart';

import '../pages/video_call_agora.dart';
import '../pages/voice_call_agora.dart';

class CallManager{

  static OverlayEntry? _videoOverlayEntry;
  // static VideoCallScreen? _videoCallScreen;
  static VideoCallAgoraScreen? _videoCallScreen;
  static OverlayEntry? _voiceOverlayEntry;
  // static VoiceCallScreen? _voiceCallScreen;
  static VoiceCallAgoraScreen? _voiceCallScreen;

  static void openVideoCall(BuildContext context,{Map? arguments}){
    _videoOverlayEntry = OverlayEntry(builder: (context) {
      return Positioned(
        top: 0,
        right: 0,
        bottom: 0,
        left: 0,
        // child: _videoCallScreen = VideoCallScreen(arguments: arguments),
        child: _videoCallScreen = VideoCallAgoraScreen(arguments: arguments),
      );
    });
    Overlay.of(context).insert(_videoOverlayEntry!);
  }

  static void hideVideoCall(){
    _videoCallScreen?.setVisible(false);
  }

  static void showVideoCall(){
    _videoCallScreen?.setVisible(true);
  }

  static void cancelVideoCall(){
    print("cancelVideoCall");
    print("${_videoCallScreen == null}");
    _videoCallScreen?.cancel();
  }

  static void closeVideoCall({String? address}){
    // _videoCallScreen?.dispose();
    _videoOverlayEntry?.remove();
  }

  static void openVoiceCall(BuildContext context,{Map? arguments}){
    _voiceOverlayEntry = OverlayEntry(
        builder: (context) {
        return Positioned(
          top: 0,
          right: 0,
          bottom: 0,
          left: 0,
          child: _voiceCallScreen = VoiceCallAgoraScreen(arguments: arguments),
        );
      }
    );
    Overlay.of(context).insert(_voiceOverlayEntry!);
  }

  static void hideVoiceCall(){
    _voiceCallScreen?.setVisible(false);
  }

  static void showVoiceCall(){
    _voiceCallScreen?.setVisible(true);
  }

  static void closeVoiceCall(){
    // Navigator.of(getCurrentContext()).pop();
    // _voiceCallScreen?.dispose();
    // _voiceCallScreen?.dispose();
    _voiceOverlayEntry?.remove();
    // Overlay.of(getCurrentContext()).dispose();
  }

  static void cancelVoiceCall(){
    _voiceCallScreen?.cancel();
  }

}