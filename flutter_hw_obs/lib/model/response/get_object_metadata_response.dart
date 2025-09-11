import 'dart:io';

import 'package:flutter_hw_obs/model/response/obs_base_response.dart';

/// 获取对象元数据的响应数据模型 (HEAD Object)
///
/// 这个响应只包含头信息，响应体为空。
class GetObjectMetadataResponse extends ObsBaseResponse {
  /// 对象大小（来自 Content-Length 头）
  final int? contentLength;

  /// 对象内容类型（来自 Content-Type 头）
  final String? contentType;

  /// 对象的 ETag
  final String? etag;

  /// 对象的最后修改时间
  final DateTime? lastModified;

  /// 对象的版本 ID
  final String? versionId;

  /// 用户的自定义元数据（通常以 x-amz-meta- 或 x-obs-meta- 开头）
  final Map<String, String> metadata;

  /// 构造函数 (兼容旧版 Dart)
  GetObjectMetadataResponse({
    required super.statusCode,
    required super.headers,
    super.statusMessage,
    super.requestId,
    this.contentLength,
    this.contentType,
    this.etag,
    this.lastModified,
    this.versionId,
    this.metadata = const {},
  });

  /// 从 HTTP 响应组件创建实例
  factory GetObjectMetadataResponse.fromResponse({
    required int statusCode,
    required Map<String, String> headers,
    String? statusMessage,
  }) {
    print('GetObjectMetadataResponse.fromResponse headers: $headers');
    // 解析逻辑与 GetObjectResponse 完全相同，因为元数据都来自响应头
    final contentLength = int.tryParse(headers['content-length'] ?? '');
    final lastModified = HttpDate.parse(headers['last-modified'] ?? '');

    // 提取自定义元数据
    final metadata = {
      for (final entry in headers.entries)
        if (entry.key.startsWith('x-obs-meta-') || entry.key.startsWith('x-amz-meta-'))
          entry.key: entry.value
    };

    return GetObjectMetadataResponse(
      statusCode: statusCode,
      headers: headers,
      statusMessage: statusMessage,
      requestId: headers['x-obs-request-id'] ?? headers['x-amz-request-id'],
      contentLength: contentLength,
      contentType: headers['content-type'],
      etag: headers['etag']?.replaceAll('"', ''),
      lastModified: lastModified,
      versionId: headers['x-obs-version-id'] ?? headers['x-amz-version-id'],
      metadata: metadata,
    );
  }

  @override
  String toString() {
    return 'GetObjectMetadataResponse(${super.toString()}, contentType: $contentType, contentLength: $contentLength, etag: $etag)';
  }
}