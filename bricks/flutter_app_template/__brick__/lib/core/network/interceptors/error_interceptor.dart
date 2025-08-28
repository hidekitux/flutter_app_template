import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final error = _mapDioErrorToCustomError(err);
    
    if (kDebugMode) {
      debugPrint('API Error: ${error.message}');
      debugPrint('Status Code: ${err.response?.statusCode}');
      debugPrint('Path: ${err.requestOptions.path}');
    }
    
    handler.next(error);
  }
  
  DioException _mapDioErrorToCustomError(DioException error) {
    String message;
    
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
        message = 'Connection timeout. Please check your internet connection.';
        break;
      case DioExceptionType.sendTimeout:
        message = 'Send timeout. Please try again.';
        break;
      case DioExceptionType.receiveTimeout:
        message = 'Receive timeout. Please try again.';
        break;
      case DioExceptionType.badResponse:
        message = _handleStatusCode(error.response?.statusCode, error.response?.data);
        break;
      case DioExceptionType.cancel:
        message = 'Request was cancelled.';
        break;
      case DioExceptionType.connectionError:
        message = 'Connection error. Please check your internet connection.';
        break;
      case DioExceptionType.badCertificate:
        message = 'Certificate error. Please contact support.';
        break;
      case DioExceptionType.unknown:
      default:
        message = 'An unexpected error occurred. Please try again.';
        break;
    }
    
    return error.copyWith(message: message);
  }
  
  String _handleStatusCode(int? statusCode, dynamic data) {
    // Try to extract error message from response
    String? serverMessage;
    if (data is Map<String, dynamic>) {
      serverMessage = data['message'] ?? data['error'] ?? data['detail'];
    }
    
    switch (statusCode) {
      case 400:
        return serverMessage ?? 'Bad request. Please check your input.';
      case 401:
        return serverMessage ?? 'Unauthorized. Please login again.';
      case 403:
        return serverMessage ?? 'Forbidden. You don\'t have permission to access this resource.';
      case 404:
        return serverMessage ?? 'Resource not found.';
      case 409:
        return serverMessage ?? 'Conflict. The resource already exists.';
      case 422:
        return serverMessage ?? 'Validation error. Please check your input.';
      case 429:
        return serverMessage ?? 'Too many requests. Please try again later.';
      case 500:
        return serverMessage ?? 'Internal server error. Please try again later.';
      case 502:
        return serverMessage ?? 'Bad gateway. Please try again later.';
      case 503:
        return serverMessage ?? 'Service unavailable. Please try again later.';
      case 504:
        return serverMessage ?? 'Gateway timeout. Please try again later.';
      default:
        return serverMessage ?? 'An error occurred. Please try again.';
    }
  }
}