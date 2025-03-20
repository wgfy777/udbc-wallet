import 'dart:convert';
import 'dart:developer';
import 'package:FlutterProject/common/encrypt_utils.dart';
import 'package:FlutterProject/common/global.dart';
import 'package:FlutterProject/common/text.dart';
import 'package:dio/dio.dart';

/**
 * Log 拦截器
 */
class LogsInterceptors extends InterceptorsWrapper {
  static List<Map> sHttpResponses = [];
  static List<String> sResponsesHttpUrl = [];

  static List<Map<String, dynamic>> sHttpRequest = [];
  static List<String> sRequestHttpUrl = [];

  static List<Map<String, dynamic>> sHttpError = [];
  static List<String> sHttpErrorUrl = [];

  static final bool DEBUG = !Global.isRelease;


  @override
  onRequest(
      RequestOptions options,
      RequestInterceptorHandler handler) async {
    if (DEBUG ) {
      print("请求url：${options.baseUrl + options.path}");
      print('请求头: ' + options.headers.toString());
      if (options.data != null) {
        print('请求参数: ' + options.data.toString());
      }
    }
    try {
      addLogic(sRequestHttpUrl, options.path ?? "");
      Map<String, dynamic> data = options.data ?? Map<String, dynamic>();
      var map = {
        "header:": {...options.headers},
      };
      if (options.method == "POST") {
        data["time"] = DateTime.now().millisecondsSinceEpoch;
        if(TextUtils.isEmpty(data["address"])){
          data["address"] = Global.profile.currentAccount?.getAddress();
        }
        var auth = EncryptUtils.encrypt(jsonEncode(data));
        print("decrypt");
        print(EncryptUtils.decrypt(auth));
        options.headers["Auth"] = auth;
        options.data = Map<dynamic, dynamic>();
        if(!options.path.contains("chat/search")){

        }

      }
      addLogic(sHttpRequest, map);
    } catch (e) {
      // print(e);
    }
    super.onRequest(options, handler);
  }

  @override
  onResponse(
      Response response,
      ResponseInterceptorHandler handler) async {
    if (DEBUG) {
      if (response != null) {
        log('返回参数: ' + response.toString());
      }
    }
    if (response.data is Map || response.data is List) {
      try {
        var data = Map<String, dynamic>();
        data["data"] = response.data;
        addLogic(sResponsesHttpUrl, response?.requestOptions?.uri?.toString() ?? "");
        addLogic(sHttpResponses, data);
      } catch (e) {
        print(e);
      }
    } else if (response.data is String) {
      try {
        var data = Map<String, dynamic>();
        data["data"] = response.data;
        addLogic(sResponsesHttpUrl, response?.requestOptions?.uri.toString() ?? "");
        addLogic(sHttpResponses, data);
      } catch (e) {
        print(e);
      }
    } else if (response.data != null) {
      try {
        String data = response.data.toJson();
        addLogic(sResponsesHttpUrl, response?.requestOptions?.uri.toString() ?? "");
        addLogic(sHttpResponses, json.decode(data));
      } catch (e) {
        print(e);
      }
    }
    super.onResponse(response, handler);
  }

  @override
  onError(DioError err,
      ErrorInterceptorHandler handler) async {
    try {
      if (DEBUG) {
        print('请求异常: ' + err.toString());
        print('请求异常信息: ' + err.response.toString() ?? "");
      }
      addLogic(sHttpErrorUrl, err.requestOptions.path ?? "null");
      var errors = Map<String, dynamic>();
      errors["error"] = err.message;
      addLogic(sHttpError, errors);
    } catch (e) {
      print(e);
    }
    super.onError(err, handler);
  }

  static addLogic(List list, data) {
    if (list.length > 20) {
      list.removeAt(0);
    }
    list.add(data);
  }
}
