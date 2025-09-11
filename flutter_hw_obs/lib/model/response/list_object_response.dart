import 'dart:async';
import 'dart:convert';
import 'package:flutter_hw_obs/model/response/obs_base_response.dart';
import 'package:xml/xml.dart';

/// [业务模型] 存储桶中单个对象的信息
class ObsObject {
  final String key;
  final DateTime lastModified;
  final String etag;
  final int size;
  final String storageClass;

  ObsObject({
    required this.key,
    required this.lastModified,
    required this.etag,
    required this.size,
    required this.storageClass,
  });

  @override
  String toString() {
    return 'ObsObject(key: $key, size: $size, lastModified: $lastModified)';
  }
}

/// [业务模型] 列举对象的响应数据模型
class ListObjectsResponse extends ObsBaseResponse {
  final List<ObsObject> objects;
  final String? bucketName;
  final String? nextMarker;
  final bool isTruncated;

  ListObjectsResponse({
    required super.statusCode,
    required super.headers,
    this.objects = const [],
    this.bucketName,
    this.nextMarker,
    this.isTruncated = false,
  });

  factory ListObjectsResponse.fromResponse({
    required int statusCode,
    required Map<String, String> headers,
    required _ListObjectsParsedDto parsedDto,
  }) {
    final objectsList = parsedDto.contents.map((contentDto) {
        return ObsObject(
          key: contentDto.key ?? '',
          lastModified: DateTime.parse(contentDto.lastModified ?? ''),
          etag: (contentDto.etag ?? '').replaceAll('"', ''),
          size: int.tryParse(contentDto.size ?? '0') ?? 0,
          storageClass: contentDto.storageClass ?? 'STANDARD',
        );
      }).toList();
    
    return ListObjectsResponse(
      statusCode: statusCode,
      headers: headers,
      bucketName: parsedDto.name,
      isTruncated: parsedDto.isTruncated == 'true',
      nextMarker: parsedDto.nextMarker,
      objects: objectsList,
    );
  }
}

/// [DTO] 代表 XML 中 <Contents> 节点解析出的原始数据
class _ObjectContentDto {
  final String? key;
  final String? lastModified;
  final String? etag;
  final String? size;
  final String? storageClass;

  _ObjectContentDto({
    this.key,
    this.lastModified,
    this.etag,
    this.size,
    this.storageClass,
  });

  factory _ObjectContentDto.fromXml(XmlElement node) {
    String? findText(String name) => node.findElements(name).firstOrNull?.innerText;
    return _ObjectContentDto(
      key: findText('Key'),
      lastModified: findText('LastModified'),
      etag: findText('ETag'),
      size: findText('Size'),
      storageClass: findText('StorageClass'),
    );
  }
}

/// [DTO] 代表整个 ListObjects XML 响应解析出的原始数据
class _ListObjectsParsedDto {
  final String? name;
  final String? isTruncated;
  final String? nextMarker;
  final List<_ObjectContentDto> contents;

  _ListObjectsParsedDto({
    this.name,
    this.isTruncated,
    this.nextMarker,
    this.contents = const [],
  });
  
  factory _ListObjectsParsedDto.fromXml(XmlElement root) {
    String? findText(String name) => root.findElements(name).firstOrNull?.innerText;
    return _ListObjectsParsedDto(
      name: findText('Name'),
      isTruncated: findText('IsTruncated'),
      nextMarker: findText('NextMarker') ?? findText('NextContinuationToken'),
      contents: root.findElements('Contents')
                      .map((node) => _ObjectContentDto.fromXml(node))
                      .toList(),
    );
  }
}

/// 解析器现在返回一个强类型的 DTO 对象
_ListObjectsParsedDto parseListObjectsXml(String xmlString) {
  if (xmlString.isEmpty) return _ListObjectsParsedDto();

  final document = XmlDocument.parse(xmlString);
  
  return _ListObjectsParsedDto.fromXml(document.rootElement);
}