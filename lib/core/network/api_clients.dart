import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:practice/data/sources/local/shared_preference/shared_preference.dart';

import 'api_endpoints.dart';
import 'error_handle.dart';

class ResponseHandle {
  static dynamic handleResponse(Response response) {
    if (response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300) {
      return response.data;
    } else {
      throw "Unexpected error occurred: ${response.statusCode}";
    }
  }
}

class ApiClient {
  static const Duration _defaultTimeout = Duration(seconds: 30);
  static const Duration _uploadTimeout = Duration(seconds: 60);

  // Dio instance configuration
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: _defaultTimeout,
      sendTimeout: _defaultTimeout,
      receiveTimeout: _defaultTimeout,
      // responseType: ResponseType.json,
    ),
  );

  static Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };


  static Future<void> headerSet({String? token}) async {
    final storedToken = await SharedPreferenceData.getToken();
    final activeToken = token ?? storedToken;

    _headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (activeToken != null && activeToken.isNotEmpty) {
      _headers['Authorization'] = 'Bearer $activeToken';
    }
    
    log("Headers Updated: $_headers");
  }

  String _normalizePath(String endpoint) => endpoint.replaceFirst(RegExp(r'^/+'), '');

  Map<String, String> _getOptionsHeaders(bool isMultipart) {
    final requestHeaders = Map<String, String>.from(_headers);
    if (isMultipart) {
      requestHeaders['Content-Type'] = 'multipart/form-data';
    }
    return requestHeaders;
  }


  Future<dynamic> _safeRequest(Future<Response> Function() request) async {
    try {
      final response = await request();
      return ResponseHandle.handleResponse(response);
    } catch (e, st) {
      final errorMessage = ErrorHandle.formatErrorMessage(e);
      log('Request failed: $errorMessage', stackTrace: st);
      
     
      throw errorMessage; 
    }
  }

  // GET Request
  Future<dynamic> getRequest({
    required String endpoints,
    Map<String, dynamic>? queryParameters,
  }) async {
    log("GET Request: ${ApiEndpoints.baseUrl}${_normalizePath(endpoints)}");
    return _safeRequest(() => _dio.get(
      _normalizePath(endpoints),
      queryParameters: queryParameters,
      options: Options(headers: _getOptionsHeaders(false)),
    ));
  }

  // POST Request
  Future<dynamic> postRequest({
    required String endpoints,
    Map<String, dynamic>? body,
    FormData? formData,
  }) async {
    log("POST Request: ${ApiEndpoints.baseUrl}${_normalizePath(endpoints)}");
    return _safeRequest(() => _dio.post(
      _normalizePath(endpoints),
      data: body ?? formData,
      options: Options(
        headers: _getOptionsHeaders(formData != null),
        sendTimeout: formData != null ? _uploadTimeout : _defaultTimeout,
      ),
    ));
  }

  // PUT Request
  Future<dynamic> putRequest({
    required String endpoints,
    required Map<String, dynamic> body,
  }) async {
    log("PUT Request: ${ApiEndpoints.baseUrl}${_normalizePath(endpoints)}");
    return _safeRequest(() => _dio.put(
      _normalizePath(endpoints),
      data: body,
      options: Options(headers: _getOptionsHeaders(false)),
    ));
  }


  Future<dynamic> patchRequest({
    required String endpoints,
    Map<String, dynamic>? body,
    FormData? formData,
  }) async {
    log("PATCH Request: ${ApiEndpoints.baseUrl}${_normalizePath(endpoints)}");
    return _safeRequest(() => _dio.patch(
      _normalizePath(endpoints),
      data: body ?? formData,
      options: Options(
        headers: _getOptionsHeaders(formData != null),
        sendTimeout: formData != null ? _uploadTimeout : _defaultTimeout,
      ),
    ));
  }

  Future<dynamic> deleteRequest({
    required String endpoints,
  }) async {
    log("DELETE Request: ${ApiEndpoints.baseUrl}${_normalizePath(endpoints)}");
    return _safeRequest(() => _dio.delete(
      _normalizePath(endpoints),
      options: Options(headers: _getOptionsHeaders(false)),
    ));
  }
}