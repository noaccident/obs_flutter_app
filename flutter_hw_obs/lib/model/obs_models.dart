import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:io';

class ObsObject {
  final Map<String, String> metadata;
  final http.ByteStream content;
  ObsObject({required this.metadata, required this.content});
  int? get contentLength => int.tryParse(metadata['content-length']?? '');
  String? get eTag => metadata['etag'];
}

class ObjectListing {
  final String bucketName;
  final String? prefix;
  final String? marker;
  final int maxKeys;
  final bool isTruncated;
  final List<ObsObjectSummary> objects;
  ObjectListing({
    required this.bucketName,
    this.prefix,
    this.marker,
    required this.maxKeys,
    required this.isTruncated,
    required this.objects,
  });
}

class ObsObjectSummary {
  final String key;
  final DateTime lastModified;
  final String eTag;
  final int size;
  final String storageClass;
  ObsObjectSummary({
    required this.key,
    required this.lastModified,
    required this.eTag,
    required this.size,
    required this.storageClass,
  });
}

class ObjectMetadata {
  final Map<String, String> _headers;
  ObjectMetadata(this._headers);
  Map<String, String> get all => _headers;
  String? operator(String key) => _headers[key.toLowerCase()];
  int? get contentLength => int.tryParse(_headers['content-length']?? '');
  String? get contentType => _headers['content-type'];
  String? get eTag => _headers['etag']?.replaceAll('"', '');
  DateTime? get lastModified {
    final value = _headers['last-modified'];
    return value!= null? HttpDate.parse(value) : null;
  }
  String? get storageClass => _headers['x-obs-storage-class'];
}

enum SignedUrlMethod { GET, PUT }

class SignedUrlRequest {
  final SignedUrlMethod method;
  final String bucketName;
  final String objectKey;
  final int expires;
  final Map<String, String>? headers;
  final Map<String, String>? queryParams;
  SignedUrlRequest({
    required this.method,
    required this.bucketName,
    required this.objectKey,
    this.expires = 3600,
    this.headers,
    this.queryParams,
  });
}