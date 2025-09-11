import 'dart:io';

import 'package:flutter_hw_obs/model/response/obs_base_response.dart';
import 'package:http/http.dart';

/// 下载（获取）对象的响应数据模型
class GetObjectResponse extends ObsBaseResponse {
  /// 对象内容的字节流
  final ByteStream body;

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

  GetObjectResponse({
    required super.statusCode,
    required super.headers,
    required this.body,
    super.statusMessage,
    super.requestId,
    this.contentLength,
    this.contentType,
    this.etag,
    this.lastModified,
    this.versionId,
    this.metadata = const {},
  });

  /// 从 HTTP 响应流创建实例
  factory GetObjectResponse.fromResponse({
    required int statusCode,
    required Map<String, String> headers,
    required ByteStream bodyStream,
    String? statusMessage,
  }) {
    final contentLength = int.tryParse(headers['content-length'] ?? '');
    final lastModified = HttpDate.parse(headers['last-modified'] ?? '');

    // 提取自定义元数据
    final metadata = {
      for (final entry in headers.entries)
        if (entry.key.startsWith('x-obs-meta-') || entry.key.startsWith('x-amz-meta-'))
          entry.key: entry.value
    };

    return GetObjectResponse(
      statusCode: statusCode,
      headers: headers,
      body: bodyStream,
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
    return 'GetObjectResponse(${super.toString()}, contentType: $contentType, contentLength: $contentLength, etag: $etag)';
  }
}