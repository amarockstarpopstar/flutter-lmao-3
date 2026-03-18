import 'package:dio/dio.dart';

import '../config/api_config.dart';

class AuthTokenInterceptor extends Interceptor {
  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    if (ApiConfig.hasApiKey) {
      options.headers['X-Api-Key'] = ApiConfig.apiKey;
    }
    handler.next(options);
  }
}
