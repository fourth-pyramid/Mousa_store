const List<String> _technicalPatterns = [
  'sqlstate',
  'mysql',
  'pdoexception',
  'queryexception',
  'eloquent',
  'integrity constraint',
  'syntax error',
  'call to undefined',
  'stack trace',
  'vendor/',
  'app/http/',
  'column not found',
  'base table or view',
  "table '",
  'errno',
  '<!doctype html',
  '<html',
  'internal server error',
  'whoops!',
];

/// Returns true when [message] contains raw server/database internals that
/// must never be shown to end users.
bool isTechnicalErrorMessage(String message) {
  final lower = message.toLowerCase();
  return _technicalPatterns.any(lower.contains);
}

/// Strips Dart `Exception:` prefixes and replaces raw backend/SQL error
/// messages with a clean localized fallback.
String sanitizeErrorMessage(
  String rawMessage, {
  String? languageCode,
}) {
  final isAr = (languageCode ?? 'ar').toLowerCase().startsWith('ar');
  final fallback = isAr
      ? 'حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى'
      : 'An unexpected error occurred, please try again';

  var cleaned = rawMessage.trim();
  while (cleaned.startsWith('Exception:')) {
    cleaned = cleaned.substring('Exception:'.length).trim();
  }

  if (cleaned.isEmpty || isTechnicalErrorMessage(cleaned)) {
    return fallback;
  }

  return cleaned;
}
