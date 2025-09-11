import 'dart:io';

import 'package:flutter_hw_obs/model/response/obs_base_response.dart';

/// 复制对象的响应数据模型
class CopyObjectResponse extends ObsBaseResponse {
  /// 新对象的 ETag
  final String? etag;

  /// 新对象的最后修改时间
  final DateTime? lastModified;

  /// 新对象的版本 ID
  final String? versionId;

  /// 源对象的版本 ID
  final String? sourceVersionId;

  CopyObjectResponse({
    required super.statusCode,
    required super.headers,
    super.statusMessage,
    super.requestId,
    this.etag,
    this.lastModified,
    this.versionId,
    this.sourceVersionId,
  });

  /// 从 HTTP 响应组件和解析后的响应体创建实例
  /// [parsedBody] 是从响应体（通常是XML）解析出的 Map
  factory CopyObjectResponse.fromResponse({
    required int statusCode,
    required Map<String, String> headers,
    String? statusMessage,
  }) {
    DateTime? lastModified;
    if (headers['last-modified'] != null) {
      lastModified = HttpDate.parse(headers['last-modified']!);
    }

    return CopyObjectResponse(
      statusCode: statusCode,
      headers: headers,
      statusMessage: statusMessage,
      requestId: headers['x-obs-request-id'] ?? headers['x-amz-request-id'],
      versionId: headers['x-obs-version-id'] ?? headers['x-amz-version-id'],
      sourceVersionId: headers['x-obs-copy-source-version-id'] ?? headers['x-amz-copy-source-version-id'],
      etag: headers['ETag']?.replaceAll('"', ''),
      lastModified: lastModified,
    );
  }
  
  @override
  String toString() {
    return 'CopyObjectResponse(${super.toString()}, etag: $etag, lastModified: $lastModified, versionId: $versionId)';
  }
}