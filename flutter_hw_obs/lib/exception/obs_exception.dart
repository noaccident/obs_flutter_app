import 'package:xml/xml.dart';

class ObsException implements Exception {
  final int statusCode;
  final String? errorCode;
  final String? errorMessage;
  final String? requestId;
  final String? hostId;

  ObsException({
    required this.statusCode,
    this.errorCode,
    this.errorMessage,
    this.requestId,
    this.hostId,
  });

  factory ObsException.fromXml(int statusCode, String xmlBody) {
    try {
      final document = XmlDocument.parse(xmlBody);
      final errorElement = document.findElements('Error').first;
      return ObsException(
        statusCode: statusCode,
        errorCode: errorElement.findElements('Code').first.innerText,
        errorMessage: errorElement.findElements('Message').first.innerText,
        requestId: errorElement.findElements('RequestId').first.innerText,
        hostId: errorElement.findElements('HostId').first.innerText,
      );
    } catch (e) {
      return ObsException(
        statusCode: statusCode,
        errorMessage: 'Failed to parse OBS error response: $xmlBody',
      );
    }
  }

  @override
  String toString() {
    return 'ObsException: statusCode=$statusCode, errorCode=$errorCode, errorMessage=$errorMessage, requestId=$requestId';
  }
}