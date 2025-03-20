import 'package:dio/dio.dart';

/**
 * header拦截器
 */
class HeaderInterceptors extends InterceptorsWrapper {
  @override
  onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    options.connectTimeout = Duration(milliseconds: 30000);
    super.onRequest(options, handler);
  }
}
