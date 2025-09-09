class ObsConfiguration {
  final String endpoint;
  final String accessKey;
  final String secretKey;
  final String securityToken;
  final String? region;
  final Duration connectionTimeout;
  final Duration socketTimeout;
  final int maxErrorRetry;

  ObsConfiguration({
    required this.endpoint,
    required this.accessKey,
    required this.secretKey,
    required this.securityToken,
    this.region,
    this.connectionTimeout = const Duration(seconds: 60),
    this.socketTimeout = const Duration(seconds: 60),
    this.maxErrorRetry = 3,
  });
}