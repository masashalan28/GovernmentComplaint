class ApiConfig {
  static const String baseUrl = 'http://127.0.0.1:8000/api/complaints';

  static String? authToken;

  static const int requestTimeout = 30;

  static void setAuthToken(String? token) {
    authToken = token;
  }

  static void clearAuthToken() {
    authToken = null;
  }

  /// بناء URL كامل للمرفق
  /// [filePath] - مسار الملف النسبي (مثل: complaints/file.pdf)

  static String buildAttachmentUrl(String filePath) {
    if (filePath.startsWith('http://') || filePath.startsWith('https://')) {
      return filePath;
    }

    // النتيجة: http://127.0.0.1:8000/storage/{filePath}
    final uri = Uri.parse(baseUrl);
    final baseUrlWithoutPath = '${uri.scheme}://${uri.host}:${uri.port}';

    final cleanPath =
        filePath.startsWith('/') ? filePath.substring(1) : filePath;

    return '$baseUrlWithoutPath/storage/$cleanPath';
  }

//url بديلة تجربة مشان الصور
  static List<String> buildAlternativeAttachmentUrls(String filePath) {
    if (filePath.startsWith('http://') || filePath.startsWith('https://')) {
      return [filePath];
    }

    final uri = Uri.parse(baseUrl);
    final baseUrlWithoutPath = '${uri.scheme}://${uri.host}:${uri.port}';
    final cleanPath =
        filePath.startsWith('/') ? filePath.substring(1) : filePath;

    return [
      '$baseUrlWithoutPath/storage/$cleanPath',
      '$baseUrlWithoutPath/api/storage/$cleanPath',
      '$baseUrlWithoutPath/public/storage/$cleanPath',
      '$baseUrlWithoutPath/$cleanPath',
    ];
  }
}
