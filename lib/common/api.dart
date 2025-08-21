import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:device_info_plus/device_info_plus.dart';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http_parser/http_parser.dart';
import 'package:provider/provider.dart';
import 'package:crypto/crypto.dart';
import 'package:convert/convert.dart';
import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'file_utils.dart';
import 'func.dart';
import 'global.dart';

class Api {
  // 在网络请求过程中可能会需要使用当前的context信息，比如在请求失败时
  // 打开一个新路由，而打开新路由需要context信息。
//  String _baseUrl =  'https://app.goodlucktrading.net/cdb-app-api/v2';
  Api([this.context]) {
    init();
    _options = Options(extra: {"context": context});
  }


  BuildContext? context;
  Options? _options;
  static Dio dio = new Dio(BaseOptions(
    baseUrl: Global.isRelease ? Global.baseURL + "/app/api" : Global.baseURL + "/app/api",
    // baseUrl: 'https://app.goodlucktrading.net/cdb-app-api/v2', //上线服务器
    headers: {
//      HttpHeaders.acceptHeader: "application/vnd.github.squirrel-girl-preview,\""
    },
  ));

  static void init() {
    // 添加缓存插件
    dio.options.connectTimeout = Duration(milliseconds: 60000);
    dio.options.receiveTimeout = Duration(milliseconds: 60000);
    // dio.interceptors.add(Global.netCache);
    // dio.interceptors.add(new LogsInterceptors());
    // 设置用户token（可能为null，代表未登录）
    dio.options.headers['Authorization'] = Global.profile.token != null  ? "Bearer ${Global.profile.token}" : "";
    dio.options.headers['lang'] = Global.profile.locale;
    dio.options.headers['appType'] = Platform.isIOS ? "ios" : "android";
    dio.options.headers['appToken'] = Global.pushToken;
    dio.options.headers['app_version'] = Global.packageInfo?.version;

    // 在调试模式下需要抓包调试，所以我们使用代理，并禁用HTTPS证书校验
//    if (!Global.isRelease) {
//      (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate =
//          (client) {
//        client.findProxy = (uri) {
//          return "PROXY 10.95.241.180:8888";
//        };
//        //代理工具会提供一个抓包的自签名证书，会通不过证书校验，所以我们禁用证书校验
//        client.badCertificateCallback =
//            (X509Certificate cert, String host, int port) => true;
//      };
//    }
  }

  String _createAuth(){
    var appkey = Global.profile.token ?? Global.defaultToken;
    var timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    var once = "";
    for(int i =0;i<6;i++){
      once = once + Random().nextInt(10).toString();
    }
    var signature = MD5(appkey+timestamp.toString()+once.toString()+Global.appSecret).substring(16);
    return 'AUTH appkey="${appkey}",timestamp="${timestamp}",once="${once}",signature="${signature}"';
  }

  Future<Map<String, dynamic>?> get(
      String path, Map<String, dynamic> map) async {
    var response = await dio.get(path,
        queryParameters: map,
        options: Options(headers: {}, extra: {'refresh': true}));
    return processResponse(response,path);
  }

  /*
    表单形式
   */
  Future<Map<String, dynamic>?> post(
      String path, Map<String, dynamic> map,
      [bool json = false]) async {
    // print("==>lang:${Global.profile.locale}");
    print("==>path:${path}");
    var response = await dio.post(path,
        data: map,
        options: json
            ? Options(contentType: "application/json", headers: {
                "Content-Type": "application/json",})
            : Options(
                contentType: "application/x-www-form-urlencoded",
                headers: {"Content-Type": "application/x-www-form-urlencoded",}));
    return processResponse(response,path);
  }

  Future<Map<String, dynamic>?> processResponse(Response response,String path) async {
    if (response.statusCode == 200) {
      var data = response.data;
      int code = int.parse( data["code"]);
      String msg = data["msg"] ?? "";
      switch(code){
        case 0:
        case 200:
          return data;
        case 500:
          throw Exception("Internal server error");
        case 8:
          Global.netCache.cache.clear();
          Global.profile.token = null;
          // showError(context, msg);
          if (context != null) {
            // Provider.of<UserModel>(context!, listen: false).user = null;
            Navigator.of(context!).pushNamedAndRemoveUntil("login", (Route route) =>false);
          }
          return null;
        default:
          if(context != null){
            showError(context, msg);
          }
          print('请求错误Path：' + path);
          throw ApiException('$msg($code)');
      }
    }
    throw Exception("Internal server error");
  }


  Future<dynamic> v1UserRegist(String? loginName,String? password) async {
    var data = await post("/v1/user/regist", {"loginName":loginName,"password":password},true);
    return data?["data"];
  }

  Future<dynamic> v1UserLogin(String? loginName,String? password) async {
    var data = await post("/v1/user/login", {"loginName":loginName,"password":password},true);
    return data?["data"];
  }
  Future<dynamic> v1AssetList() async {
    var data = await post("/v1/asset/list", {},true);
    return data?["data"];
  }
  Future<dynamic> v1AssetChargeInfo() async {
    var data = await post("/v1/asset/charge/info", {},true);
    return data?["data"];
  }
  Future<dynamic> v1AssetWithdrawInfo() async {
    var data = await post("/v1/asset/withdraw/info", {},true);
    return data?["data"];
  }
  Future<dynamic> v1ExchangeInfo() async {
    var data = await post("/v1/exchange/info", {},true);
    return data?["data"];
  }
  Future<dynamic> v1AssetWithdraw(String? symbol,String? symbolType,String? amount,String? toAddress) async {
    var data = await post("/v1/asset/withdraw", {"symbol":symbol,"symbolType":symbolType,"amount":amount,"toAddress":toAddress,},true);
    return data?["data"];
  }
  Future<dynamic> v1AssetLogList(String? symbol,int? pageNum,int? pageSize) async {
    var data = await post("/v1/asset/log/list", {"symbol":symbol,"pageNum":pageNum,"pageSize":pageSize},true);
    return data?["data"];
  }
  Future<dynamic> v1AssetChargeList(String? symbol,int? pageNum,int? pageSize) async {
    var data = await post("/v1/asset/charge/list", {"symbol":symbol,"pageNum":pageNum,"pageSize":pageSize},true);
    return data?["data"];
  }
  Future<dynamic> v1AssetWithdrawList(String? symbol,int? pageNum,int? pageSize) async {
    var data = await post("/v1/asset/withdraw/list", {"symbol":symbol,"pageNum":pageNum,"pageSize":pageSize},true);
    return data?["data"];
  }
  Future<dynamic> v1ExchangeList(int? pageNum,int? pageSize) async {
    var data = await post("/v1/exchange/list", {"pageNum":pageNum,"pageSize":pageSize},true);
    return data?["data"];
  }
  Future<dynamic> v1ExchangeSubmit(String? symbolFrom,String? symbolTo,String? amount) async {
    var data = await post("/v1/exchange/submit", {"symbolFrom":symbolFrom,"symbolTo":symbolTo,"amount":amount},true);
    return data?["data"];
  }


  //上传图片
  Future<dynamic> upLoadAvatar(File image) async {
    String imagePath = image.path;
    FormData formData = FormData.fromMap({
      "file": await MultipartFile.fromFile(
        imagePath,
        filename: imagePath.substring(imagePath.lastIndexOf("/") + 1),
      )
    });
    var result = await dio.post("/face/upload",
      data: formData,
      options: Options(
          contentType: "application/x-www-form-urlencoded",
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
            "lang": Global.profile.locale,
            "app_version": Global.packageInfo?.version
          }),
      onSendProgress: (int count, int total) {},
    );
    print("---->" + result.toString());
    var response = await processResponse(result,'face/upload');
    print("----->" + response.toString());
    return response;
  }

  //下载文件
  Future<dynamic> download(String urlPath, String savePath, {DownloadProgressCallBack? downloadProgressCallBack}) async {
    return await dio.download(urlPath, savePath, onReceiveProgress: downloadProgressCallBack);
  }

  //上传文件
  Future<dynamic> upLoadFile3(File file,String? address,{ProgressCallback? progressCallback}) async {
    String fileName = file.path.substring(file.path.lastIndexOf("/")+1);
    List<String> fileNames = fileName.split(".");
    String name = fileNames[0].substring(0,min(fileNames[0].length, 50));
    fileName = name +"."+ (fileNames.length > 1 ? fileNames[1]:"");

    var multipartFile = await MultipartFile.fromFile(
      file.path,
      filename: fileName,
    );

    FormData formData = FormData.fromMap({"file": multipartFile,"address": address});

    var result = await dio.put("/upload",
      data: formData,
      onSendProgress: progressCallback,
    );

    if(result.statusCode != 200){
      throw ApiException('${result.statusMessage}(${result.statusCode})');
    }

    // print("---->" + result.toString());
    Map<String,dynamic> map = {};
    var response = await processResponse(result,'upload');
    map["url"] = response?["url"];
    map["fileId"] = -1;
    return map;
  }

  //上传文件
  Future<dynamic> upLoadFile(File file,String? address,{ProgressCallback? progressCallback}) async {
    String fileName = file.path.substring(file.path.lastIndexOf("/")+1);
    // String name = fileName.substring(0,fileName.lastIndexOf("."));
    // String type = fileName.substring(fileName.lastIndexOf("."));
    // fileName = name + type;
    var data = await post("/aws/sign", {"fileName":fileName,"address":address},true);
    print(data);
    String preUrl = data?['data']["preUrl"];
    String urlImage = data?['data']["urlImage"];
    int fileId = data?['data']["fileId"];

    // int totalBytes = file.lengthSync();



    // var response = await http.put(Uri.parse(preUrl),body: await file.readAsBytes());
    // print("---->" + response.statusCode.toString());

    Dio dio = Dio();

    Uint8List fileBytes = file.readAsBytesSync();

    Options options = Options(
        contentType: MediaType('application', FileUtils.getType(file.path) ?? "").mimeType,
        headers: {
          'Accept': "*/*",
          'Content-Length': fileBytes.length,
          'Connection': 'keep-alive',
          'User-Agent': 'PostmanRuntime/7.32.3',
          'Accept-Encoding': 'gzip, deflate, br'
        }
    );

    var result = await dio.put(preUrl,
      data: file.openRead(),
      options: options,
      onSendProgress: progressCallback,
    );

    if(result.statusCode != 200){
      throw ApiException('${result.statusMessage}(${result.statusCode})');
    }

    // print("---->" + result.toString());
    Map<String,dynamic> map = {};
    map["url"] = urlImage;
    map["fileId"] = fileId;
    return map;
  }

  //上传文件
  Future<dynamic> upLoadFile2(File file,String? address,{ProgressCallback? progressCallback}) async {
    String fileName = file.path.substring(file.path.lastIndexOf("/")+1);
    // String name = fileName.substring(0,fileName.lastIndexOf("."));
    // String type = fileName.substring(fileName.lastIndexOf("."));
    // fileName = name + type;
    var data = await post("/oss/access", {"fileName":fileName,"address":address},true);
    print(data);
    String preUrl = data?['data']["host"];
    String urlImage = data?['data']["fileUrl"];
    var fileId = data?['data']["signature"];

    Dio dio = Dio();
    FormData formData = FormData.fromMap({
      "file": await MultipartFile.fromFile(
        file.path,
        filename: fileName,
        contentType: MediaType('application', FileUtils.getType(file.path) ?? "")
      ),
      "OSSAccessKeyId": data?['data']["OSSAccessKeyId"],
      "policy": data?['data']["policy"],
      "signature": data?['data']["signature"],
      "key": data?['data']["key"],
      "expire": data?['data']["expire"],
      "success_action_status": data?['data']["success_action_status"],
    });
    var result = await dio.post(preUrl,
      data: formData,
      onSendProgress: progressCallback,
    );

    if(result.statusCode != 200){
      throw ApiException('${result.statusMessage}(${result.statusCode})');
    }

    // print("---->" + result.toString());
    Map<String,dynamic> map = {};
    map["url"] = urlImage;
    map["fileId"] = null;
    return map;
  }

  //上传多文件
  Future<dynamic> upLoadFiles(List<File> files) async {

    List uploadList = [];
    for (var file in files) {
      var multipartFile = await MultipartFile.fromFile(
        file.path,
        filename: file.path.substring(file.path.lastIndexOf("/") + 1),
      );
      uploadList.add(multipartFile);
    }

    FormData formData = FormData.fromMap({"files": uploadList});

    var result = await dio.post("/upload/file",
      data: formData,
      options: Options(
          contentType: "application/x-www-form-urlencoded",
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
            "lang": Global.profile.locale,
            "app_version": Global.packageInfo?.version
          }),
      onSendProgress: (int count, int total) {},
    );
    print("---->" + result.toString());
    var response = await processResponse(result,'upload/file');
    print("----->" + response.toString());
    return response;
  }


  //上传证件
  Future<dynamic> upLoadCredentialToAdvance(File frontImage,File backImage,String region,String cardType) async {
    FormData formData = FormData.fromMap({
      "frontFile": await MultipartFile.fromFile(
        frontImage.path,
        filename: frontImage.path.substring(frontImage.path.lastIndexOf("/") + 1),
      ),
      "backImage": await MultipartFile.fromFile(
        backImage.path,
        filename: backImage.path.substring(backImage.path.lastIndexOf("/") + 1),
      ),
      "region": region,
      "cardType": cardType,
    });
    var result = await dio.post("/upload/file",
      data: formData,
      options: Options(
          contentType: "application/x-www-form-urlencoded",
          headers: {
            "Content-Type": "application/x-www-form-urlencoded",
            "lang": Global.profile.locale,
            "auth": _createAuth(),
            "app_version": Global.packageInfo?.version
          }),
      onSendProgress: (int count, int total) {},
    );
    print("---->" + result.toString());
    var response = await processResponse(result,'upload/file');
    print("----->" + response.toString());
    return response;
  }

  String _readAndroidBuildData(AndroidDeviceInfo build) {
    return "{" +
        "\"version.securityPatch\": \"${build.version.securityPatch},\"" +
        "\"version.sdkInt\": \"${build.version.sdkInt},\"" +
        "\"version.release\": \"${build.version.release},\"" +
        "\"version.previewSdkInt\": \"${build.version.previewSdkInt},\"" +
        "\"version.incremental\": \"${build.version.incremental},\"" +
        "\"version.codename\": \"${build.version.codename},\"" +
        "\"version.baseOS\": \"${build.version.baseOS},\"" +
        "\"board\": \"${build.board},\"" +
        "\"bootloader\": \"${build.bootloader},\"" +
        "\"brand\": \"${build.brand},\"" +
        "\"device\": \"${build.device},\"" +
        "\"display\": \"${build.display},\"" +
        "\"fingerprint\": \"${build.fingerprint},\"" +
        "\"hardware\": \"${build.hardware},\"" +
        "\"host\": \"${build.host},\"" +
        "\"id\": \"${build.id},\"" +
        "\"manufacturer\": \"${build.manufacturer},\"" +
        "\"model\": \"${build.model},\"" +
        "\"product\": \"${build.product},\"" +
        "\"supported32BitAbis\": \"${build.supported32BitAbis},\"" +
        "\"supported64BitAbis\": \"${build.supported64BitAbis},\"" +
        "\"supportedAbis\": \"${build.supportedAbis},\"" +
        "\"tags\": \"${build.tags},\"" +
        "\"type\": \"${build.type},\"" +
        "\"isPhysicalDevice\": \"${build.isPhysicalDevice},\"" +
        "\"androidId\": \"${build.id},\"" +
        "\"systemFeatures\": \"${build.systemFeatures},\"" +
        "}";
  }

  String _readIosDeviceInfo(IosDeviceInfo data) {
    return "{" +
        "\"name\": \"${data.name},\"" +
        "\"systemName\": \"${data.systemName},\"" +
        "\"systemVersion\": \"${data.systemVersion},\"" +
        "\"model\": \"${data.model},\"" +
        "\"localizedModel\": \"${data.localizedModel},\"" +
        "\"identifierForVendor\": \"${data.identifierForVendor},\"" +
        "\"isPhysicalDevice\": \"${data.isPhysicalDevice},\"" +
        "\"utsname.sysname:\": \"${data.utsname.sysname},\"" +
        "\"utsname.nodename:\": \"${data.utsname.nodename},\"" +
        "\"utsname.release:\": \"${data.utsname.release},\"" +
        "\"utsname.version:\": \"${data.utsname.version},\"" +
        "\"utsname.machine:\": \"${data.utsname.machine},\"" +
        "}";
  }

  String _generateMD5(String data) {
    var content = new Utf8Encoder().convert(data);
    var digest = md5.convert(content);
    // 这里其实就是 digest.toString()
    return hex.encode(digest.bytes);
  }
}

typedef DownloadProgressCallBack = Function(int count, int total);