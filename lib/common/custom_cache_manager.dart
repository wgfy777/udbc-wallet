
import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class CustomCacheManager {

  static const key = 'CustomCacheManager';

  static CacheManager instance = CacheManager(
    Config(
      key,
      stalePeriod: const Duration(days: 100),
      maxNrOfCacheObjects: 500,
      repo: JsonCacheInfoRepository(databaseName: key),
      fileService: HttpFileService(),
    ),
  );


  static Future<String?> getCacheWeb(String url) async {
    // 检查页面是否已缓存
    FileInfo? fileInfo = await instance.getFileFromCache(url);
    if (fileInfo != null && fileInfo.validTill.isAfter(DateTime.now())) {
      // 如果页面已缓存并且没有过期，则从缓存中读取并返回页面内容
      return fileInfo.file.path;
    } else {
      // 如果页面未缓存或已过期，则下载并缓存页面
      try{
        File file = await instance.getSingleFile(url);
        return file.path;
      }catch(e){
        return null;
      }
    }
  }

}