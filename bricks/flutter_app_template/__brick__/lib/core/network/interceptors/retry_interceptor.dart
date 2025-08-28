import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class RetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxRetries;
  final Duration retryDelay;
  
  RetryInterceptor({
    required this.dio,
    this.maxRetries = 3,
    this.retryDelay = const Duration(seconds: 1),
  });
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (_shouldRetry(err) && err.requestOptions.extra['retryCount'] != maxRetries) {
      final retryCount = (err.requestOptions.extra['retryCount'] ?? 0) as int;
      
      if (kDebugMode) {
        debugPrint('Retrying request... Attempt ${retryCount + 1}/$maxRetries');
      }
      
      err.requestOptions.extra['retryCount'] = retryCount + 1;
      
      // Wait before retrying
      await Future.delayed(retryDelay * (retryCount + 1));
      
      try {
        final response = await dio.fetch(err.requestOptions);
        handler.resolve(response);
      } catch (e) {
        handler.next(err);
      }
    } else {
      handler.next(err);
    }
  }
  
  bool _shouldRetry(DioException err) {
    // Retry on network errors
    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout) {
      return true;
    }
    
    // Retry on specific status codes
    if (err.type == DioExceptionType.badResponse) {
      final statusCode = err.response?.statusCode;
      // Retry on 5xx errors and specific 4xx errors
      if (statusCode != null && (statusCode >= 500 || statusCode == 429)) {
        return true;
      }
    }
    
    // Retry on socket exceptions
    if (err.error is SocketException) {
      return true;
    }
    
    return false;
  }
}