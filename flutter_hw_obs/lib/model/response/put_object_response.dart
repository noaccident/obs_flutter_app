import 'package:flutter_hw_obs/model/response/obs_base_response.dart';

/// 上传对象的响应数据模型
class PutObjectResponse extends ObsBaseResponse {
  /// 对象的 ETag，是对象内容的 MD5 哈希值
  final String? etag;

  /// 对象的版本 ID（如果桶开启了版本控制）
  final String? versionId;

  PutObjectResponse({
    required super.statusCode,
    required super.headers,
    super.statusMessage,
    super.requestId,
    this.etag,
    this.versionId,
  });

  /// 从 HTTP 响应组件创建实例
  factory PutObjectResponse.fromResponse({
    required int statusCode,
    required Map<String, String> headers,
    String? statusMessage,
  }) {
    return PutObjectResponse(
      statusCode: statusCode,
      headers: headers,
      statusMessage: statusMessage,
      // 不同的服务商可能使用不同的请求ID头，例如 x-amz-request-id, x-obs-request-id 等
      requestId: headers['x-obs-request-id'] ?? headers['x-amz-request-id'],
      etag: headers['etag']?.replaceAll('"', ''),
      versionId: headers['x-obs-version-id'] ?? headers['x-amz-version-id'],
    );
  }

  @override
  String toString() {
    return 'PutObjectResponse(${super.toString()}, etag: $etag, versionId: $versionId)';
  }
}