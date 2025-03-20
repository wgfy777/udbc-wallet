class ApiException implements Exception {
  final dynamic message;

  final int code;

  ApiException([this.message, this.code = 500]);

  String toString() {
    Object message = this.message;
    if (message == null) return "Exception";
    return "Exception: $message, Code: $code";
  }
}