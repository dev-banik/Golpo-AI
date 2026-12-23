import 'dart:convert';

import '../../core/errors/app_exception.dart';

/// Extracts and decodes the first JSON object from an LLM response.
/// Tolerates ```json fences and leading/trailing prose.
Map<String, dynamic> extractJsonObject(String raw) {
  var s = raw.trim();
  final fence = RegExp(r'```(?:json|JSON)?\s*([\s\S]*?)```').firstMatch(s);
  if (fence != null) s = fence.group(1)!.trim();

  try {
    final v = jsonDecode(s);
    if (v is Map<String, dynamic>) return v;
    if (v is List && v.isNotEmpty && v.first is Map<String, dynamic>) return v.first as Map<String, dynamic>;
  } catch (_) {}

  final start = s.indexOf('{');
  if (start < 0) throw AppException(AppErrorKind.badOutput, 'no JSON object in response');
  final end = _matchingBrace(s, start);
  if (end < 0) throw AppException(AppErrorKind.badOutput, 'unterminated JSON object');
  try {
    final v = jsonDecode(s.substring(start, end + 1));
    if (v is Map<String, dynamic>) return v;
  } catch (e) {
    throw AppException(AppErrorKind.badOutput, 'invalid JSON: $e');
  }
  throw AppException(AppErrorKind.badOutput, 'JSON root is not an object');
}

/// Index of the brace closing the object that starts at [start], honouring
/// string literals and escapes. -1 when not found.
int _matchingBrace(String s, int start) {
  var depth = 0;
  var inString = false;
  var escaped = false;
  for (var i = start; i < s.length; i++) {
    final c = s[i];
    if (inString) {
      if (escaped) {
        escaped = false;
      } else if (c == r'\') {
        escaped = true;
      } else if (c == '"') {
        inString = false;
      }
      continue;
    }
    if (c == '"') {
      inString = true;
    } else if (c == '{') {
      depth++;
    } else if (c == '}') {
      depth--;
      if (depth == 0) return i;
    }
  }
  return -1;
}
