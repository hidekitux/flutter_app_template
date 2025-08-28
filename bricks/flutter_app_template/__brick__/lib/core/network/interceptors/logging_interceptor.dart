import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    debugPrint('┌────── Request ──────');
    debugPrint('│ ${options.method} ${options.uri}');
    debugPrint('│ Headers: ${options.headers}');
    if (options.data != null) {
      try {
        final data = json.encode(options.data);
        debugPrint('│ Body: $data');
      } catch (e) {
        debugPrint('│ Body: ${options.data}');
      }
    }
    debugPrint('└─────────────────────');
    
    handler.next(options);
  }
  
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    debugPrint('┌────── Response ──────');
    debugPrint('│ ${response.statusCode} ${response.statusMessage}');
    debugPrint('│ ${response.requestOptions.method} ${response.requestOptions.uri}');
    if (response.data != null) {
      try {
        final data = json.encode(response.data);
        if (data.length > 500) {
          debugPrint('│ Body: ${data.substring(0, 500)}...');
        } else {
          debugPrint('│ Body: $data');
        }
      } catch (e) {
        debugPrint('│ Body: ${response.data}');
      }
    }
    debugPrint('└──────────────────────');
    
    handler.next(response);
  }
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    debugPrint('┌────── Error ──────');
    debugPrint('│ ${err.type}');
    debugPrint('│ ${err.message}');
    debugPrint('│ ${err.requestOptions.method} ${err.requestOptions.uri}');
    if (err.response != null) {
      debugPrint('│ Status: ${err.response!.statusCode} ${err.response!.statusMessage}');
      if (err.response!.data != null) {
        try {
          final data = json.encode(err.response!.data);
          debugPrint('│ Body: $data');
        } catch (e) {
          debugPrint('│ Body: ${err.response!.data}');
        }
      }
    }
    debugPrint('└────────────────────');
    
    handler.next(err);
  }
}