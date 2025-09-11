import 'package:flutter_hw_obs/model/response/obs_base_response.dart';

/// 删除对象的响应数据模型
class DeleteObjectResponse extends ObsBaseResponse {
  /// 对象的版本 ID（如果删除了特定版本或创建了删除标记）
  final String? versionId;

  /// 是否创建了删除标记（在版本控制的桶中）
  final bool? deleteMarker;

  DeleteObjectResponse({
    required super.statusCode,
    required super.headers,
    super.statusMessage,
    super.requestId,
    this.versionId,
    this.deleteMarker,
  });

  /// 从 HTTP 响应组件创建实例
  factory DeleteObjectResponse.fromResponse({
    required int statusCode,
    required Map<String, String> headers,
    String? statusMessage,
  }) {
    // 'x-amz-delete-marker' 的值可能是 'true' 或 'false'
    final deleteMarkerHeader = headers['x-obs-delete-marker'] ?? headers['x-amz-delete-marker'];
    
    return DeleteObjectResponse(
      statusCode: statusCode,
      headers: headers,
      statusMessage: statusMessage,
      requestId: headers['x-obs-request-id'] ?? headers['x-amz-request-id'],
      versionId: headers['x-obs-version-id'] ?? headers['x-amz-version-id'],
      deleteMarker: deleteMarkerHeader == 'true',
    );
  }

  @override
  String toString() {
    return 'DeleteObjectResponse(${super.toString()}, versionId: $versionId, deleteMarker: $deleteMarker)';
  }
}