
import 'dart:io';
import 'package:FlutterProject/common/func.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as Img;

class FileUtils{

  static bool isImage(File file){
    final bytes = file.readAsBytesSync();
    final image = Img.decodeImage(bytes);
    return image != null;
  }

  static String? getName(String? path){
    if(path == null){
      return null;
    }
    List<String> pathComponents = path.split('/');
    String fileName = pathComponents.last;
    return fileName;
  }

  static String? getType(String? path){
    if(path == null){
      return null;
    }
    List<String> pathComponents = path.split('/');
    String fileName = pathComponents.last;
    return fileName.split(".").last;
  }


  static Future<int?> getSize(String? path) async {
    if(path == null){
      return 0;
    }
    var file = File(path);
    var exists = await file.exists();
    if(exists){
      var length = await file.length();
      return length;
    }
    return 0;
  }


  static bool isFileUrl(String url) {
    var texts = url.split("/");
    if(texts.length == 0){
      return false;
    }
    return texts[texts.length-1].contains(".");
  }

}