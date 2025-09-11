/// OBS 响应数据的基类
abstract class ObsBaseResponse {
  /// HTTP 状态码
  final int statusCode;

  /// HTTP 状态消息 (例如 "OK", "Not Found")
  final String? statusMessage;

  /// 唯一的请求 ID，用于追踪和调试
  final String? requestId;

  /// 完整的响应头
  final Map<String, String> headers;

  ObsBaseResponse({
    required this.statusCode,
    required this.headers,
    this.statusMessage,
    this.requestId,
  });

  /// 判断请求是否成功 (状态码为 2xx)
  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  @override
  String toString() {
    return 'statusCode: $statusCode, statusMessage: $statusMessage, requestId: $requestId';
  }
}