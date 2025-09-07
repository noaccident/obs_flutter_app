enum LogLevel { none, basic, headers, body }

class ObsLogger {
  static LogLevel level = LogLevel.none;

  static void logRequest(String method, Uri url, {Map<String, String>? headers, String? body}) {
    if (level.index >= LogLevel.basic.index) print('--> $method ${url.toString()}');
    if (level.index >= LogLevel.headers.index && headers!= null) {
      headers.forEach((key, value) => print('$key: $value'));
    }
    if (level.index >= LogLevel.body.index && body!= null && body.isNotEmpty) print('\n$body');
    if (level.index >= LogLevel.basic.index) print('--> END $method');
  }

  static void logResponse(int statusCode, {Map<String, String>? headers, String? body}) {
    if (level.index >= LogLevel.basic.index) print('<-- $statusCode');
    if (level.index >= LogLevel.headers.index && headers!= null) {
      headers.forEach((key, value) => print('$key: $value'));
    }
    if (level.index >= LogLevel.body.index && body!= null && body.isNotEmpty) print('\n$body');
    if (level.index >= LogLevel.basic.index) print('<-- END HTTP');
  }

  static void logError(dynamic error) {
    if (level.index > LogLevel.none.index) print('*** OBS Request Error: $error');
  }
}