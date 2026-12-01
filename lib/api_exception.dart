
import 'package:dio/dio.dart';

/// Our own error type.
/// The UI never deals with DioException directly.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  /// Converts any DioException into a user-friendly ApiException.
  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException(
          "Connection timed out. Please try again.",
        );

      case DioExceptionType.sendTimeout:
        return const ApiException(
          "Sending the request took too long.",
        );

      case DioExceptionType.receiveTimeout:
        return const ApiException(
          "The server took too long to respond.",
        );

      case DioExceptionType.transformTimeout:
        return const ApiException(
          "Processing the response took too long.",
        );

      case DioExceptionType.connectionError:
        return const ApiException("No internet connection.");

      case DioExceptionType.cancel:
        return const ApiException("Request was cancelled.");

      case DioExceptionType.badCertificate:
        return const ApiException(
          "Secure connection failed (bad certificate).",
        );

      case DioExceptionType.badResponse:
        return ApiException._fromResponse(e.response);

      case DioExceptionType.unknown:
        return const ApiException(
          "Something went wrong. Please try again.",
        );
    }
  }

  /// Extracts the server error message from errors[0].detail.
  static String? _extractDetail(dynamic data) {
    if (data is! Map) return null;

    final errors = data['errors'];

    if (errors is List && errors.isNotEmpty) {
      final firstError = errors.first;

      if (firstError is Map) {
        final detail = firstError['detail'];

        if (detail is String && detail.trim().isNotEmpty) {
          return detail.trim();
        }
      }
    }

    return null;
  }

  /// Handles HTTP error responses.
  factory ApiException._fromResponse(Response? response) {
    final code = response?.statusCode;
    final detail = _extractDetail(response?.data);

    // Prefer the exact message returned by the API.
    if (detail != null) {
      return ApiException(detail, statusCode: code);
    }

    switch (code) {
      case 400:
        return ApiException(
          "Bad request. Please check your request parameters.",
          statusCode: code,
        );

      case 401:
        return ApiException(
          "Unauthorized. Please log in again.",
          statusCode: code,
        );

      case 403:
        return ApiException(
          "You don't have permission to do this.",
          statusCode: code,
        );

      case 404:
        return ApiException(
          "Requested data was not found.",
          statusCode: code,
        );

      case 406:
        return ApiException(
          "The requested format is not acceptable.",
          statusCode: code,
        );

      case 429:
        return ApiException(
          "Too many requests. Slow down a little.",
          statusCode: code,
        );

      case 500:
      case 502:
      case 503:
        return ApiException(
          "Server error. Please try again later.",
          statusCode: code,
        );

      default:
        return ApiException(
          "Unexpected error ($code).",
          statusCode: code,
        );
    }
  }

  @override
  String toString() => message;
}
