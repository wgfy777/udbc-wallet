import 'dart:io';
import 'dart:ui';

import 'package:FlutterProject/common/text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../i10n/localization_intl.dart';
import 'func.dart';

class ImageUtils{

  static Future<bool> saveImage(BuildContext context,String? imagePath) async {

    if(TextUtils.isEmpty(imagePath))return false;

    Permission filePermission = Platform.isIOS ? Permission.photos : Permission.storage;
    PermissionStatus? status = await filePermission.status;
    if (!status.isGranted) {
      Map<Permission, PermissionStatus> statuses = await [filePermission].request();
      status = statuses[Platform.isIOS ? Permission.photos : Permission.storage];
    }

    if(status?.isGranted == true){
      final bytes = await File(imagePath!).readAsBytes();
      final Directory tempDir = await getTemporaryDirectory();
      final imageFile = File(tempDir.path+"/${DateTime.now().millisecondsSinceEpoch}.png");
      final result = await ImageGallerySaverPlus.saveImage(bytes,quality: 100);
      await imageFile.writeAsBytes(bytes);
      showSuccess(context, LanguageLocalizations.of(context).save_success);
      return result["isSuccess"];
    }
    return false;

  }

}