
import 'package:just_audio/just_audio.dart';

import '../models/message.dart';

class SmartAudioPlayer{

  AudioPlayer? audioPlayer = AudioPlayer();
  String? currentPath;
  Function(PlayerState)? _currentListen;
  late Function(PlayerState) _listenPlayerState = initListen();


  Function(PlayerState) initListen(){
    return (state){
      if(_currentListen != null){
        _currentListen!(state);
      }
    };
  }


  void playFromAsset(String? path) async {
    if(path == null){
      return;
    }
    currentPath = path;
    final duration = await audioPlayer?.setAsset(path);
    audioPlayer?.setLoopMode(LoopMode.all);
    audioPlayer?.play();
  }

  void playFromNative(String? path,{void Function(PlayerState)? listenPlayerState}) async {
    if(path == null){
      return;
    }
    if(_currentListen != null){
      _currentListen!(PlayerState(false,ProcessingState.completed));
    }
    _currentListen = listenPlayerState;
    currentPath = path;
    final duration = await audioPlayer?.setFilePath(path);
    audioPlayer?.playerStateStream.listen(_listenPlayerState);
    print("duration $duration");
    audioPlayer?.play();
  }

  Future<int?> getDurationFromNative(String? path) async {
    if(path == null){
      return 0;
    }
    audioPlayer = AudioPlayer();
    final duration = await audioPlayer?.setFilePath(path);
    return duration?.inSeconds;
  }

  void stop() async {
    audioPlayer?.stop();
  }

  void pause() async {
    audioPlayer?.pause();
  }

  void play() async {
    audioPlayer?.play();
  }

  void dispose() async {
    audioPlayer?.dispose();
  }

  void setVolume(double volume) async {
    audioPlayer?.setVolume(volume);

  }

}