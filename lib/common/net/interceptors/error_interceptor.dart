import 'package:dio/dio.dart';
import 'package:FlutterProject/common/net/code.dart';
import 'package:FlutterProject/common/net/result_data.dart';

/**
 * 错误拦截
 */
class ErrorInterceptors extends InterceptorsWrapper {
  final Dio _dio;

  ErrorInterceptors(this._dio);


}
