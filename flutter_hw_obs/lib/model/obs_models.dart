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