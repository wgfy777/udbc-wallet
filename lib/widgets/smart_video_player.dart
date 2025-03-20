import 'dart:io';

import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';



class SmartVideoPlayer extends StatefulWidget {

  final String? path;
  final String? url;
  final ValueChanged<String>? onSize;
  final double? uploadProgress;

  SmartVideoPlayer({
    Key? key,
    this.path,
    this.url,
    this.onSize,
    this.uploadProgress = 0,
  }) : super(key: key);

  @override
  State createState() => _SmartVideoPlayerState();

}

class _SmartVideoPlayerState extends State<SmartVideoPlayer>  {

  late VideoPlayerController _controller;
  GlobalKey _key = GlobalKey();
  double _width = 200;
  double _height = 200;

  @override
  void initState() {
    super.initState();
    // if(widget.path != null){
    //   _controller = VideoPlayerController.file(File(widget.path!))
    //     ..initialize().then((_) {
    //       setState(() {});
    //     });
    // } else if(widget.url != null){
    //   _controller = VideoPlayerController.networkUrl(Uri.parse(widget.url!))
    //     ..initialize().then((_) {
    //       setState(() {});
    //     });
    // }

    // WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
    //   var renderBox = _key.currentContext?.findRenderObject() as RenderBox;
    //   if(renderBox != null){
    //     setState(() {
    //       _width = renderBox.size.height * _controller.value.aspectRatio;
    //     });
    //   }
    // });



  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print("aspectRatio ${_controller.value.aspectRatio}");
    return _controller.value.isInitialized
        ? Container(
            height: (_controller.value.aspectRatio > 1 ? _height / _controller.value.aspectRatio  : _height ),
            width: _height * (_controller.value.aspectRatio > 1 ? 1 : (_controller.value.aspectRatio)),
            color: ColorStyle.themeColor,
            child: Stack(
              children: [
                Align(
                  alignment: Alignment.center,
                  child: AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(
                      _controller,
                    ),
                  ),
                ),
                if(widget.uploadProgress == 0 || widget.uploadProgress == 100)Align(
                  alignment: Alignment.center,
                  child: Container(
                    child: Icon(Icons.play_arrow,size: 36,color: ColorStyle.white,),
                    decoration: BoxDecoration(
                      color: ColorStyle.black.withAlpha(50),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(width: 1,color: ColorStyle.white)
                    ),
                  ),
                ),
                if(widget.uploadProgress != 0 && widget.uploadProgress != 100)Align(
                  alignment: Alignment.center,
                  child: Container(
                    width: 8,
                    height: 8,
                    child: CircularProgressIndicator(
                      strokeWidth: 16,
                      valueColor: AlwaysStoppedAnimation<Color>(ColorStyle.white),
                      value: widget.uploadProgress! / 100,
                    ),
                    // decoration: BoxDecoration(
                    //     borderRadius: BorderRadius.circular(20),
                    //     border: Border.all(width: 1,color: ColorStyle.white)
                    // ),
                  ),
                ),
              ],
            ),
          )
        : Container(
            height: (_controller.value.aspectRatio > 1 ? _height * ( 1 - (_height / _controller.value.aspectRatio) / _height)  : _height ),
            width: _height * (_controller.value.aspectRatio > 1 ? 1 : (1 - _controller.value.aspectRatio)),
          );
  }


  Future<String> getThumbnail() async {
    var videoPath = widget.url ?? widget.path;
    var thumbPath;
    String thumPhotoPath = videoPath!;//video是视频地址
    var fileName = thumPhotoPath.substring(thumPhotoPath.lastIndexOf("/"));
    var dir = await getTemporaryDirectory();
    fileName = fileName.split(".")[0] + ".png";
    var targetPath = dir.absolute.path +"/"+fileName;
    File photoPath = File(targetPath);

    var pathBool = await photoPath.exists();
    if (pathBool) {
      thumbPath = photoPath;
    } else if (!pathBool) {
      XFile? thumbnailPath = await VideoThumbnail.thumbnailFile(
          video: widget.url!,
          maxWidth: 300,
          quality: 25);
      thumbPath = thumbnailPath.path;
    }
    return thumbPath;

  }


}
