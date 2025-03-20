import 'dart:io';

import 'package:FlutterProject/common/db_manager.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:FlutterProject/common/websocket_manager.dart';
import 'package:FlutterProject/i10n/localization_intl.dart';
import 'package:FlutterProject/widgets/smart_text_field.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:FlutterProject/common/style/common_style.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

import 'package:image/image.dart' as Img;

import '../common/custom_cache_manager.dart';
import '../models/message.dart';


class MediaThumbnail extends StatefulWidget {

  final Message? message;
  final String? url;
  final String? path;
  final double? width;
  final double? height;
  final double maxWidth;
  final double maxHeight;
  final int? type;
  final double? uploadProgress;

  MediaThumbnail({
    Key? key,
    this.message,
    this.url,
    this.path,
    this.width,
    this.height,
    this.maxWidth = 200,
    this.maxHeight = 200,
    this.type,
    this.uploadProgress = 0,
  }) : super(key: key);

  @override
  State createState() => _MediaThumbnailState();

}

class _MediaThumbnailState extends State<MediaThumbnail>  {

  double ratio = 1;
  double _height = 200;
  double _width = 200;
  String? path;

  @override
  void initState() {
    super.initState();
    if(widget.maxWidth < _width){
      _width = widget.maxWidth;
    }
    if(widget.maxHeight < _height){
      _height = widget.maxHeight;
    }

    if(widget.width != null){
      ratio = widget.width! / widget.height!;
      if(ratio <= 0){
        ratio = 0;
      }
    }
    _width = _height * (ratio >= 1 ? 0.8 : ((1 - ratio) < 0.6 ? 0.6 : 1 - ratio));
    if(_width > 300){
      _width = 300;
    }
    path = widget.path;
    if(!TextUtils.isEmpty(widget.url) && !widget.url!.startsWith("http")){
      path = widget.url;
    }
    initImage();
  }


  void initImage() async {
    var exists = false;
    if(!TextUtils.isEmpty(widget.path)){
      exists = await File(widget.path!).exists();
    }
    if(!exists){
      if(TextUtils.isEmpty(widget.url)){
        if(widget.message?.msgType == 5){
          var file = await CustomCacheManager.instance.getSingleFile(widget.message!.content!);
          XFile? thumbnailPath = await VideoThumbnail.thumbnailFile(
              video: file.path,
              maxWidth: 200,
              maxHeight: 500,
              quality: 60);
          setState(() {
            path = thumbnailPath.path;
            widget.message?.thumbnailPath = thumbnailPath.path;
            if(widget.message != null){
              DBManager.saveMessageObject(widget.message!);
              WebSocketManager.sendMessageNotification(widget.message);
            }
          });
        }
        return;
      }
      var file = await CustomCacheManager.instance.getSingleFile(widget.url!);
      setState(() {
        path = file.path;
        widget.message?.thumbnailPath = file.path;
        if(widget.message != null){
          DBManager.saveMessageObject(widget.message!);
          WebSocketManager.sendMessageNotification(widget.message);
        }
      });
    }else{
      path = widget.path;
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _width,
      color: ColorStyle.gray,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: AspectRatio(
              aspectRatio: ratio,
              child: !TextUtils.isEmpty(path) ? Image.file(
                File(path!) ,
              ) : Container(),
            ),
          ),
          if((widget.uploadProgress == null || widget.uploadProgress == 0 || widget.uploadProgress == 100) && widget.type != 6)Align(
            alignment: Alignment.center,
            child: Container(
              child: Icon(Icons.play_arrow,size: _width / 3,color: ColorStyle.white,),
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
            ),
          ),
        ],
      ),
    );
  }



}
