import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class AuthInterceptor extends Interceptor {
  String? _accessToken;
  
  void updateToken(String? token) {
    _accessToken = token;
  }
  
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add authorization header if token exists
    if (_accessToken != null && _accessToken!.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $_accessToken';
    }
    
    // Add custom headers
    options.headers['X-Platform'] = defaultTargetPlatform.name;
    options.headers['X-App-Version'] = '1.0.0'; // TODO: Get from package info
    
    handler.next(options);
  }
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Token expired or invalid
      // TODO: Implement token refresh logic
      
      // For now, just clear the token
      _accessToken = null;
      
      // You could retry the request with a new token here
      // final newToken = await refreshToken();
      // if (newToken != null) {
      //   updateToken(newToken);
      //   final clonedRequest = await _retry(err.requestOptions);
      //   return handler.resolve(clonedRequest);
      // }
    }
    
    handler.next(err);
  }
  
  Future<Response<dynamic>> _retry(RequestOptions requestOptions) async {
    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    
    return Dio().request<dynamic>(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }
}