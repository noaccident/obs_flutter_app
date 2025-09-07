class ObsConfiguration {
  final String endpoint;
  final String accessKey;
  final String secretKey;
  final String? region;
  final Duration connectionTimeout;
  final Duration socketTimeout;
  final int maxErrorRetry;

  ObsConfiguration({
    required this.endpoint,
    required this.accessKey,
    required this.secretKey,
    this.region,
    this.connectionTimeout = const Duration(seconds: 60),
    this.socketTimeout = const Duration(seconds: 60),
    this.maxErrorRetry = 3,
  });
}