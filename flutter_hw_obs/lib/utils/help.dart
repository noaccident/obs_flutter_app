import 'dart:io';

DateTime? _tryParseHttpDate(String? dateString) {
  if (dateString == null || dateString.isEmpty) {
    return null;
  }
  try {
    // 使用 dart:io 内置的 HttpDate 解析
    return HttpDate.parse(dateString);
  } on FormatException {
    // 如果日期格式非法，捕获异常并返回 null，保证程序健壮性
    return null;
  }
}