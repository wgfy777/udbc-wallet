import 'package:dio/dio.dart';
import 'package:FlutterProject/common/net/code.dart';
import 'package:FlutterProject/common/net/result_data.dart';

/**
 * 响应体解析
 */
class ResponseInterceptors extends InterceptorsWrapper {
  @override
  onResponse(Response response,
      ResponseInterceptorHandler handler) async {
    var value;
    if (response.statusCode == 200) {
      var data = response.data;
      int code = data["code"];
      String msg = data["msg"];
      if (code == 0 || code == 1) {//请求响应成功
        value = new ResultData(data, code, msg);
        return value;
      } else if (code == 401) {
         value = new ResultData(data, code, msg);
         return value;
      }
    }
    value = new ResultData(null, -1, "Internal server error");
    return value;
  }
}
