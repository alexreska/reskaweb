import 'dart:convert';

/// Safely decode a JSON response body, guarding against common server / proxy issues
/// where HTML (error pages, WAF, 502 gateway, maintenance pages) is returned instead
/// of the expected JSON. Returns the decoded dynamic value on success or throws a
/// [FormatException] with a descriptive message.
dynamic safeJsonDecode(String body, {String? contentType}) {
  final normalized = body.trimLeft();

  // Quick cheap checks before attempting jsonDecode
  final looksLikeHtml = normalized.startsWith('<!DOCTYPE') ||
      normalized.startsWith('<html') ||
      normalized.startsWith('<head') ||
      normalized.startsWith('<body');

  if (looksLikeHtml || (contentType != null && !_isLikelyJsonContentType(contentType))) {
    final preview = normalized.replaceAll(RegExp(r'\s+'), ' ');
    final snippet = preview.length > 160 ? '${preview.substring(0, 160)}…' : preview;
    throw FormatException(
      'Non-JSON response received${contentType != null ? ' (content-type: $contentType)' : ''}: $snippet',
    );
  }

  try {
    return jsonDecode(body);
  } catch (e) {
    // Re-throw with extra context
    final preview = normalized.replaceAll(RegExp(r'\s+'), ' ');
    final snippet = preview.length > 160 ? '${preview.substring(0, 160)}…' : preview;
    throw FormatException('Failed to parse JSON: $e. Body snippet: $snippet');
  }
}

bool _isLikelyJsonContentType(String contentType) {
  final lower = contentType.toLowerCase();
  // Accept typical JSON variants
  return lower.contains('application/json') ||
      lower.contains('+json') ||
      lower.contains('text/json');
}
