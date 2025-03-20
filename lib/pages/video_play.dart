import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/func.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/switch_tab_item.dart';
import 'package:card_swiper/card_swiper.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:uuid/uuid.dart';
import 'package:video_player/video_player.dart';

import '../common/custom_cache_manager.dart';
import '../common/style/common_style.dart';
import '../models/message.dart';
import '../widgets/appbar.dart';
import '../widgets/smart_text_field.dart';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class VideoPlayScreen extends StatefulWidget {

  VideoPlayScreen({
    Key? key,
    @required this.arguments
  }) : super(key: key);

  final Map? arguments;

  @override
  State createState() => new _VideoPlayScreenState();

}

class _VideoPlayScreenState extends State<VideoPlayScreen> with WidgetsBindingObserver {


  late VideoPlayerController _controller;
  bool initialize = false;
  bool _isVideoPlaying = false;

  @override
  void initState() {
    super.initState();

    initVideo();

  }


  void initVideo() async {

    var exists = false;
    if(widget.arguments?['path'] != null){
      exists = await File(widget.arguments?['path']).exists();
    }
    if(exists){
      _controller = VideoPlayerController.file(File(widget.arguments?['path']!))
        ..initialize().then((_) {
          initialize = true;
          _controller.addListener(_onVideoPlayerUpdated);
          _controller.setLooping(false);
          setState(() {});
          _controller.play();
        });
    } else if(widget.arguments?['url'] != null){
      cacheVideo(widget.arguments?['url']);
    }

  }

  @override
  void dispose() {
    _controller.removeListener(_onVideoPlayerUpdated);
    _controller.dispose();
    super.dispose();
  }



  Future<String> cacheVideo(String videoUrl) async {
    var videoFile = await CustomCacheManager.instance.getSingleFile(videoUrl);
    XFile? thumbnailPath = await VideoThumbnail.thumbnailFile(
        video: videoFile.path,
        maxWidth: 200,
        maxHeight: 500,
        quality: 60);
    Message message = widget.arguments?['message'];
    message.thumbnailPath = thumbnailPath.path;
    DBManager.saveMessageObject(message);
    _controller = VideoPlayerController.file(videoFile);
    _controller.initialize().then((_) {
      initialize = true;
      _controller.setLooping(false);
      _controller.addListener(_onVideoPlayerUpdated);
      setState(() {});
      _controller.play();
    });
    return videoFile.path;
  }

  void _onVideoPlayerUpdated() {
    final bool isPlaying = _controller.value.isPlaying;
    print(isPlaying);
    if (_controller.value.isCompleted) {
      // 视频播放结束
      print('视频播放结束');
    }

    setState(() {

    });

  }


  @override
  Widget build(BuildContext context) {
    return new Scaffold(
        backgroundColor: ColorStyle.black,
        body: Container(
          alignment: Alignment.center,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if(initialize)AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: <Widget>[
                    VideoPlayer(_controller),
                    _ControlsOverlay(controller: _controller),
                    VideoProgressIndicator(_controller, allowScrubbing: true,colors: VideoProgressColors(
                      playedColor: ColorStyle.themeColor,
                    ),),
                  ],
                ),
              ),

              if(!initialize)CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(ColorStyle.themeColor),
              ),

              Align(
                alignment: Alignment.bottomLeft,
                child: GestureDetector(
                  child: Container(
                    margin: EdgeInsets.only(left: 15,bottom: 15),
                    child: Icon(Icons.close,size: 30,color: ColorStyle.white,),
                    decoration: BoxDecoration(
                        color: ColorStyle.white.withAlpha(100),
                        borderRadius: BorderRadius.circular(40)
                    ),
                  ),
                  onTap: (){
                    Navigator.of(context).pop();
                  },
                ),
              )
            ],
          ),
        ),
    );

  }



}

class _ControlsOverlay extends StatelessWidget {
  const _ControlsOverlay({required this.controller});

  static const List<Duration> _exampleCaptionOffsets = <Duration>[
    Duration(seconds: -10),
    Duration(seconds: -3),
    Duration(seconds: -1, milliseconds: -500),
    Duration(milliseconds: -250),
    Duration.zero,
    Duration(milliseconds: 250),
    Duration(seconds: 1, milliseconds: 500),
    Duration(seconds: 3),
    Duration(seconds: 10),
  ];
  static const List<double> _examplePlaybackRates = <double>[
    0.25,
    0.5,
    1.0,
    1.5,
    2.0,
    3.0,
    5.0,
    10.0,
  ];

  final VideoPlayerController controller;


  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 50),
          reverseDuration: const Duration(milliseconds: 200),
          child: controller.value.isPlaying
              ? const SizedBox.shrink()
              : Container(
            color: Colors.black26,
            child: const Center(
              child: Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 100.0,
                semanticLabel: 'Play',
              ),
            ),
          ),
        ),
        GestureDetector(
          onTap: () {
            if(controller.value.isCompleted){
              controller.seekTo(Duration.zero);
              controller.play();
            }else{
              controller.value.isPlaying ? controller.pause() : controller.play();
            }
          },
        ),
        // Align(
        //   alignment: Alignment.topLeft,
        //   child: PopupMenuButton<Duration>(
        //     initialValue: controller.value.captionOffset,
        //     tooltip: 'Caption Offset',
        //     onSelected: (Duration delay) {
        //       controller.setCaptionOffset(delay);
        //     },
        //     itemBuilder: (BuildContext context) {
        //       return <PopupMenuItem<Duration>>[
        //         for (final Duration offsetDuration in _exampleCaptionOffsets)
        //           PopupMenuItem<Duration>(
        //             value: offsetDuration,
        //             child: Text('${offsetDuration.inMilliseconds}ms'),
        //           )
        //       ];
        //     },
        //     child: Padding(
        //       padding: const EdgeInsets.symmetric(
        //         // Using less vertical padding as the text is also longer
        //         // horizontally, so it feels like it would need more spacing
        //         // horizontally (matching the aspect ratio of the video).
        //         vertical: 12,
        //         horizontal: 16,
        //       ),
        //       child: Text('${controller.value.captionOffset.inMilliseconds}ms'),
        //     ),
        //   ),
        // ),
        // Align(
        //   alignment: Alignment.topRight,
        //   child: PopupMenuButton<double>(
        //     initialValue: controller.value.playbackSpeed,
        //     tooltip: 'Playback speed',
        //     onSelected: (double speed) {
        //       controller.setPlaybackSpeed(speed);
        //     },
        //     itemBuilder: (BuildContext context) {
        //       return <PopupMenuItem<double>>[
        //         for (final double speed in _examplePlaybackRates)
        //           PopupMenuItem<double>(
        //             value: speed,
        //             child: Text('${speed}x'),
        //           )
        //       ];
        //     },
        //     child: Padding(
        //       padding: const EdgeInsets.symmetric(
        //         // Using less vertical padding as the text is also longer
        //         // horizontally, so it feels like it would need more spacing
        //         // horizontally (matching the aspect ratio of the video).
        //         vertical: 12,
        //         horizontal: 16,
        //       ),
        //       child: Text('${controller.value.playbackSpeed}x'),
        //     ),
        //   ),
        // ),
      ],
    );
  }
}
