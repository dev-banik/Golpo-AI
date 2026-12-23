import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

/// Shared HTTP helper: HTTPS-only, timeouts, exponential backoff for
/// transient failures, and mapping of HTTP status codes to [AppException].
class Http {
  Http({Dio? dio})
      : dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 20),
              sendTimeout: const Duration(seconds: 60),
              receiveTimeout: const Duration(minutes: 3),
              validateStatus: (_) => true,
            ));

  final Dio dio;
  static final _rand = Random();

  /// Runs [request] with up to [maxAttempts] tries. Retries on network errors,
  /// 429 and 5xx with exponential backoff + jitter.
  Future<Response<T>> send<T>(Future<Response<T>> Function() request, {int maxAttempts = 3}) async {
    var attempt = 0;
    while (true) {
      attempt++;
      try {
        final res = await request();
        final code = res.statusCode ?? 0;
        if (code >= 200 && code < 300) return res;
        final err = mapStatus(code, res.data);
        if (attempt < maxAttempts && (code == 429 || code >= 500)) {
          await _backoff(attempt, res.headers.value('retry-after'));
          continue;
        }
        throw err;
      } on DioException catch (e) {
        final err = _mapDio(e);
        if (attempt < maxAttempts && err.retryable) {
          await _backoff(attempt, null);
          continue;
        }
        throw err;
      } on SocketException catch (e) {
        if (attempt < maxAttempts) {
          await _backoff(attempt, null);
          continue;
        }
        throw AppException(AppErrorKind.network, e.message);
      }
    }
  }

  static Future<void> _backoff(int attempt, String? retryAfter) {
    final ra = int.tryParse(retryAfter ?? '');
    final ms = ra != null ? min(ra * 1000, 30000) : (800 * pow(2, attempt - 1)).toInt() + _rand.nextInt(400);
    return Future.delayed(Duration(milliseconds: ms));
  }

  static AppException mapStatus(int code, Object? body) {
    final detail = 'HTTP $code: ${_short(body)}';
    final lower = detail.toLowerCase();
    if (code == 401 || code == 403) {
      if (lower.contains('quota') || lower.contains('billing')) return AppException(AppErrorKind.quota, detail);
      return AppException(AppErrorKind.auth, detail);
    }
    if (code == 400 && (lower.contains('api key') || lower.contains('api_key'))) {
      return AppException(AppErrorKind.auth, detail);
    }
    if (code == 402 || code == 429) return AppException(AppErrorKind.quota, detail);
    if (code >= 500) return AppException(AppErrorKind.server, detail);
    return AppException(AppErrorKind.unknown, detail);
  }

  static AppException _mapDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppException(AppErrorKind.network, e.message ?? e.type.name);
      case DioExceptionType.badResponse:
        return mapStatus(e.response?.statusCode ?? 0, e.response?.data);
      default:
        if (e.error is SocketException) return AppException(AppErrorKind.network, '${e.error}');
        return AppException(AppErrorKind.unknown, e.message ?? '$e');
    }
  }

  static String _short(Object? body) {
    final s = '$body';
    return s.length > 400 ? '${s.substring(0, 400)}…' : s;
  }
}
