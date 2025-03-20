import 'dart:io';

import 'package:FlutterProject/common/text.dart';
import 'package:flutter/cupertino.dart';
import 'package:gallery_saver_plus/gallery_saver.dart';
import 'package:permission_handler/permission_handler.dart';

class VideoUtils{

  static Future<bool> saveVideo(BuildContext context,String? videoPath) async {
    if (TextUtils.isEmpty(videoPath)) return false;

    Permission filePermission = Platform.isIOS ? Permission.photos : Permission.storage;
    PermissionStatus? status = await filePermission.status;
    if (!status.isGranted) {
      Map<Permission, PermissionStatus> statuses = await [filePermission].request();
      status = statuses[Platform.isIOS ? Permission.photos : Permission.storage];
    }

    if(status?.isGranted == true){
      final result = await GallerySaver.saveVideo( videoPath!, albumName: '${DateTime.now().millisecondsSinceEpoch}.mp4');
      return result ?? false;
    }

    return false;

  }

}