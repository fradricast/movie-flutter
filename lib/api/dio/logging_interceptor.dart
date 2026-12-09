import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:movies_test/utilities/utilities.dart';

class LoggingInterceptor extends InterceptorsWrapper {
  @override
  Future onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    AppLog.log("${options.method} REQUEST ====================================", '');
    AppLog.log("URL", _maskedUri(options.uri));
    AppLog.log("HEADERS", jsonEncode(_maskedHeaders(options.headers)));
    if (options.method == 'GET') {
      AppLog.log("PARAMS", _maskedParams(options.queryParameters));
    } else {
      if (options.data is FormData) {
        final formData = options.data as FormData;
        try {
          if (formData.fields.isNotEmpty) {
            AppLog.log("PARAM", jsonEncode(formData.fields.first.value));
          } else {
            AppLog.log("PARAM", "FormData without fields");
          }
        } catch (e) {
          AppLog.log("PARAM ERROR", "Failed to parse FormData");
        }
      } else if (options.data is Map) {
        AppLog.log("PARAM", jsonEncode(options.data));
      } else {
        AppLog.log("PARAM", options.data?.toString() ?? "null");
      }
    }

    return super.onRequest(options, handler);
  }

  Uri _maskedUri(Uri uri) {
    if (!uri.queryParameters.containsKey('api_key')) return uri;
    final masked = Map<String, String>.from(uri.queryParameters);
    masked['api_key'] = '***';
    return uri.replace(queryParameters: masked);
  }

  Map<String, dynamic> _maskedHeaders(Map<String, dynamic> headers) {
    final masked = Map<String, dynamic>.from(headers);
    if (masked.containsKey('Authorization')) {
      masked['Authorization'] = 'Bearer ***';
    }
    return masked;
  }

  Map<String, dynamic> _maskedParams(Map<String, dynamic> params) {
    if (!params.containsKey('api_key')) return params;
    final masked = Map<String, dynamic>.from(params);
    masked['api_key'] = '***';
    return masked;
  }

  @override
  Future onResponse(Response response, ResponseInterceptorHandler handler) async {
    AppLog.log("${response.requestOptions.method} RESPONSE ====================================", '');
    AppLog.log("${response.statusCode} URL", _maskedUri(response.realUri));
    try {
      AppLog.log("RESPONSE", jsonEncode(response.data));
    } catch (e) {
      AppLog.log("RESPONSE", response.data?.toString() ?? 'null');
    }
    return super.onResponse(response, handler);
  }

  @override
  Future onError(DioException err, ErrorInterceptorHandler handler) async {
    AppLog.log("ERROR ====================================", '');
    AppLog.log("${err.type} URL", _maskedUri(err.requestOptions.uri));

    return super.onError(err, handler);
  }

  static final LoggingInterceptor _instance = LoggingInterceptor._internal();

  factory LoggingInterceptor() {
    return _instance;
  }

  LoggingInterceptor._internal();
}
