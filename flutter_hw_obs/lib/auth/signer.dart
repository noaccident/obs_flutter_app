import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:intl/intl.dart';

class V2Signer {
  static String sign({
    required String method,
    required String accessKey,
    required String secretKey,
    required Map<String, String> headers,
    required String bucketName,
    String? objectKey,
    String? subResource,
  }) {
    final contentMd5 = headers['Content-MD5']?? '';
    final contentType = headers['Content-Type']?? '';
    final date = headers['Date']?? getFormattedDate();
    final canonicalizedHeaders = _buildCanonicalizedHeaders(headers);
    final canonicalizedResource = _buildCanonicalizedResource(bucketName, objectKey, subResource);

    final stringToSign = '$method\n'
        '$contentMd5\n'
        '$contentType\n'
        '$date\n'
        '$canonicalizedHeaders'
        '$canonicalizedResource';
        
    final hmacSha1 = Hmac(sha1, utf8.encode(secretKey));
    final digest = hmacSha1.convert(utf8.encode(stringToSign));
    final signature = base64.encode(digest.bytes);

    return 'OBS $accessKey:$signature';
  }

  static String signUrl({
    required String method,
    required String accessKey,
    required String secretKey,
    String? securityToken,
    required String bucketName,
    required String objectKey,
    required int expires,
    Map<String, String>? headers,
  }) {
    String? subResource;
    if (securityToken != null && securityToken.isNotEmpty) {
      subResource = "?x-obs-security-token=" + securityToken;
    }

    final stringToSign = '$method\n'
        '\n'
        '\n'
        '$expires\n'
        '${_buildCanonicalizedHeaders(headers?? {})}'
        '${_buildCanonicalizedResource(bucketName, objectKey, subResource)}';

    final hmacSha1 = Hmac(sha1, utf8.encode(secretKey));
    final digest = hmacSha1.convert(utf8.encode(stringToSign));
    return base64.encode(digest.bytes);
  }

  static String getFormattedDate() {
    final now = DateTime.now().toUtc();
    final formatter = DateFormat('EEE, dd MMM yyyy HH:mm:ss \'GMT\'', 'en_US');
    return formatter.format(now);
  }

  static String _buildCanonicalizedHeaders(Map<String, String> headers) {
    final obsHeaders = headers.entries
      .where((entry) => entry.key.toLowerCase().startsWith('x-obs-'))
      .toList();

    if (obsHeaders.isEmpty) return '';

    obsHeaders.sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()));

    final Map<String, List<String>> groupedHeaders = {};
    for (var entry in obsHeaders) {
      final key = entry.key.toLowerCase();
      groupedHeaders.putIfAbsent(key, () =>[]).add(entry.value.trim());
    }

    final buffer = StringBuffer();
    groupedHeaders.forEach((key, values) {
      buffer.write('$key:${values.join(',')}\n');
    });

    return buffer.toString();
  }

  static String _buildCanonicalizedResource(String bucketName, String? objectKey, String? subResource) {
    var resource = '/$bucketName/';
    if (objectKey!= null) resource += objectKey;
    if (subResource!= null) resource += subResource;
    return resource;
  }
}