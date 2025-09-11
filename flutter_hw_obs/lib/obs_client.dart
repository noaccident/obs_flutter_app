import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_hw_obs/model/response/copy_object_response.dart';
import 'package:flutter_hw_obs/model/response/delete_object_response.dart';
import 'package:flutter_hw_obs/model/response/get_object_metadata_response.dart';
import 'package:flutter_hw_obs/model/response/get_object_response.dart';
import 'package:flutter_hw_obs/model/response/list_object_response.dart';
import 'package:flutter_hw_obs/model/response/put_object_response.dart';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:crypto/crypto.dart';
import 'package:xml/xml.dart';

import 'auth/signer.dart';
import 'exception/obs_exception.dart';
import 'log/obs_logger.dart';
import 'model/obs_models.dart';
import 'obs_configuration.dart';

export 'auth/signer.dart';
export 'exception/obs_exception.dart';
export 'log/obs_logger.dart';
export 'model/obs_models.dart';
export 'obs_configuration.dart';

class ObsClient {
  final ObsConfiguration _config;
  final http.Client _httpClient;

  ObsClient({required ObsConfiguration configuration})
      : _config = configuration,
        _httpClient = http.Client();

  void close() {
    _httpClient.close();
  }

  Future<PutObjectResponse> putObject(
    String bucketName,
    String objectKey,
    dynamic data, {
    Map<String, String>? metadata,
  }) async {
    final uri = Uri.https('$bucketName.${_config.endpoint}', '/$objectKey');
    
    Uint8List bodyBytes;
    if (data is File) {
      bodyBytes = await data.readAsBytes();
    } else if (data is Uint8List) {
      bodyBytes = data;
    } else {
      throw ArgumentError('Data must be a File or Uint8List.');
    }

    final headers = <String, String>{
      'Date': V2Signer.getFormattedDate(),
      'Content-Length': bodyBytes.length.toString(),
      'Content-Type': lookupMimeType(objectKey)?? 'application/octet-stream',
      'Content-MD5': base64.encode(md5.convert(bodyBytes).bytes),
      ...?metadata,
    };

    if (_config.securityToken!=null && _config.securityToken!.isNotEmpty) {
      headers.putIfAbsent("x-obs-security-token", () => _config.securityToken ?? "");
    }

    headers['Authorization'] = V2Signer.sign(
      method: 'PUT',
      accessKey: _config.accessKey,
      secretKey: _config.secretKey,
      headers: headers,
      bucketName: bucketName,
      objectKey: uri.path.substring(1),
    );

    ObsLogger.logRequest('PUT', uri, headers: headers);
    
    final response = await _httpClient.put(uri, headers: headers, body: bodyBytes);

    ObsLogger.logResponse(response.statusCode, headers: response.headers, body: response.body);

    if (response.statusCode >= 300) {
      throw ObsException.fromXml(response.statusCode, response.body);
    }

    return PutObjectResponse.fromResponse(
      statusCode: response.statusCode,
      headers: response.headers,
      statusMessage: response.reasonPhrase,
    );
  }

  Future<GetObjectResponse> getObject(String bucketName, String objectKey) async {
    final uri = Uri.https('$bucketName.${_config.endpoint}', '/$objectKey');
    
    final headers = {'Date': V2Signer.getFormattedDate()};

    if (_config.securityToken!=null && _config.securityToken!.isNotEmpty) {
      headers.putIfAbsent("x-obs-security-token", () => _config.securityToken ?? "");
    }

    headers['Authorization'] = V2Signer.sign(
      method: 'GET',
      accessKey: _config.accessKey,
      secretKey: _config.secretKey,
      headers: headers,
      bucketName: bucketName,
      objectKey: uri.path.substring(1),
    );

    final request = http.Request('GET', uri)..headers.addAll(headers);
    ObsLogger.logRequest('GET', uri, headers: headers);

    final streamedResponse = await _httpClient.send(request);
    ObsLogger.logResponse(streamedResponse.statusCode, headers: streamedResponse.headers);

    if (streamedResponse.statusCode >= 300) {
      final body = await streamedResponse.stream.bytesToString();
      throw ObsException.fromXml(streamedResponse.statusCode, body);
    }

    return GetObjectResponse(
      statusCode: streamedResponse.statusCode,
      headers: streamedResponse.headers,
      body: streamedResponse.stream,
      statusMessage: streamedResponse.reasonPhrase,
    );
  }

  Future<ListObjectsResponse> listObjects(
    String bucketName, {
    String? prefix,
    String? marker,
    int maxKeys = 1000,
  }) async {
    final queryParams = <String, String>{'max-keys': maxKeys.toString()};
    if (prefix!= null) queryParams['prefix'] = prefix;
    if (marker!= null) queryParams['marker'] = marker;

    final uri = Uri.https('$bucketName.${_config.endpoint}', '/')
      .replace(queryParameters: queryParams);
    
    final headers = {'Date': V2Signer.getFormattedDate()};

    if (_config.securityToken!=null && _config.securityToken!.isNotEmpty) {
      headers.putIfAbsent("x-obs-security-token", () => _config.securityToken ?? "");
    }

    headers['Authorization'] = V2Signer.sign(
      method: 'GET',
      accessKey: _config.accessKey,
      secretKey: _config.secretKey,
      headers: headers,
      bucketName: bucketName,
    );

    ObsLogger.logRequest('GET', uri, headers: headers);
    
    final response = await _httpClient.get(uri, headers: headers);

    ObsLogger.logResponse(response.statusCode, headers: response.headers, body: response.body);
    
    if (response.statusCode >= 300) {
      throw ObsException.fromXml(response.statusCode, response.body);
    }

    final parsedDto = parseListObjectsXml(response.body);

    return ListObjectsResponse.fromResponse(
      statusCode: response.statusCode,
      headers: response.headers,
      parsedDto: parsedDto,
    );
  }

  Future<GetObjectMetadataResponse> getObjectMetadata(String bucketName, String objectKey) async {
    final uri = Uri.https('$bucketName.${_config.endpoint}', '/$objectKey');
    
    final headers = {'Date': V2Signer.getFormattedDate()};

    if (_config.securityToken!=null && _config.securityToken!.isNotEmpty) {
      headers.putIfAbsent("x-obs-security-token", () => _config.securityToken ?? "");
    }

    headers['Authorization'] = V2Signer.sign(
      method: 'HEAD',
      accessKey: _config.accessKey,
      secretKey: _config.secretKey,
      headers: headers,
      bucketName: bucketName,
      objectKey: uri.path.substring(1),
    );

    ObsLogger.logRequest('HEAD', uri, headers: headers);
    
    final response = await _httpClient.head(uri, headers: headers);

    ObsLogger.logResponse(response.statusCode, headers: response.headers);

    if (response.statusCode >= 300) {
      throw ObsException(statusCode: response.statusCode, errorMessage: 'Failed to get object metadata.');
    }

    return GetObjectMetadataResponse.fromResponse(
      statusCode: response.statusCode,
      headers: response.headers,
      statusMessage: response.reasonPhrase,
    );
  }

  Future<DeleteObjectResponse> deleteObject(String bucketName, String objectKey) async {
    final uri = Uri.https('$bucketName.${_config.endpoint}', '/$objectKey');
    
    final headers = {'Date': V2Signer.getFormattedDate()};

    if (_config.securityToken!=null && _config.securityToken!.isNotEmpty) {
      headers.putIfAbsent("x-obs-security-token", () => _config.securityToken ?? "");
    }

    headers['Authorization'] = V2Signer.sign(
      method: 'DELETE',
      accessKey: _config.accessKey,
      secretKey: _config.secretKey,
      headers: headers,
      bucketName: bucketName,
      objectKey: uri.path.substring(1),
    );

    ObsLogger.logRequest('DELETE', uri, headers: headers);

    final response = await _httpClient.delete(uri, headers: headers);

    ObsLogger.logResponse(response.statusCode, headers: response.headers, body: response.body);
    
    if (response.statusCode >= 300) {
      throw ObsException.fromXml(response.statusCode, response.body);
    }

    return DeleteObjectResponse.fromResponse(
      statusCode: response.statusCode,
      headers: response.headers,
      statusMessage: response.reasonPhrase,
    );
  }

  Future<CopyObjectResponse> copyObject(
    String sourceBucket,
    String sourceKey,
    String destBucket,
    String destKey,
  ) async {
    final uri = Uri.https('$destBucket.${_config.endpoint}', '/$destKey');
    final _sourceKey = Uri.https('$sourceBucket.${_config.endpoint}', '/$sourceKey').path.substring(1);
    final headers = <String, String>{
      'Date': V2Signer.getFormattedDate(),
      'x-obs-copy-source': '/$sourceBucket/$_sourceKey',
    };

    if (_config.securityToken!=null && _config.securityToken!.isNotEmpty) {
      headers.putIfAbsent("x-obs-security-token", () => _config.securityToken ?? "");
    }

    headers['Authorization'] = V2Signer.sign(
      method: 'PUT',
      accessKey: _config.accessKey,
      secretKey: _config.secretKey,
      headers: headers,
      bucketName: destBucket,
      objectKey: uri.path.substring(1),
    );

    ObsLogger.logRequest('PUT', uri, headers: headers);

    final response = await _httpClient.put(uri, headers: headers);

    ObsLogger.logResponse(response.statusCode, headers: response.headers, body: response.body);

    if (response.statusCode >= 300) {
      throw ObsException.fromXml(response.statusCode, response.body);
    }

    return CopyObjectResponse.fromResponse(
      statusCode: response.statusCode,
      headers: response.headers,
      statusMessage: response.reasonPhrase,
    );
  }

  String createSignedUrl(SignedUrlRequest request) {
    final expires = (DateTime.now().millisecondsSinceEpoch ~/ 1000) + request.expires;

    final uri = Uri.https('${request.bucketName}.${_config.endpoint}', '/${request.objectKey}');

    final signature = V2Signer.signUrl(
      method: request.method.name,
      accessKey: _config.accessKey,
      secretKey: _config.secretKey,
      securityToken: _config.securityToken,
      bucketName: request.bucketName,
      objectKey: uri.path.substring(1),
      expires: expires,
      headers: request.headers,
    );


    final queryParams = {
      'AccessKeyId': _config.accessKey,
      'Expires': expires.toString(),
      'Signature': signature,
      ...?request.queryParams,
    };

    if (_config.securityToken!.isNotEmpty) {
      queryParams.putIfAbsent("x-obs-security-token", () => _config.securityToken ?? "");
    }

    return uri.replace(queryParameters: queryParams).toString();
  }

}