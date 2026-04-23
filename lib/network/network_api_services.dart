// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'app_exception.dart';
import 'base_api_services.dart';

class NetworkApiServices extends BaseApiServices {
  @override
  Future<dynamic> getGetApiResponse(String url, {String? token}) async {
    dynamic responseJson;
    try {
      final headers = <String, String>{};
      if (token != null) headers['Authorization'] = 'Bearer $token';
      final response = await http
          .get(Uri.parse(url), headers: headers)
          .timeout(const Duration(seconds: 30));

      if (kDebugMode) print("GET Api Url: $url");

      responseJson = returnRequest(response);
    } on SocketException {
      throw FetchDataException("No Internet Connection");
    } on TimeoutException {
      throw FetchDataException("Request timed out. Please try again.");
    }
    return responseJson;
  }

  @override
  Future<dynamic> getPostApiResponse(String url, dynamic data, {String? token}) async {
    dynamic responseJson;
    try {
      final headers = <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      };
      if (token != null) headers['Authorization'] = 'Bearer $token';
      final response = await http
          .post(Uri.parse(url), headers: headers, body: jsonEncode(data))
          .timeout(const Duration(seconds: 30));

      if (kDebugMode) {
        print("POST Api Url: $url");
        print("Request Body: $data");
      }

      responseJson = returnRequest(response);
    } on SocketException {
      throw FetchDataException("No Internet Connection");
    } on TimeoutException {
      throw FetchDataException("Request timed out. Please try again.");
    }
    return responseJson;
  }

  dynamic returnRequest(http.Response response) {
    if (response.body.isEmpty) return {};

    switch (response.statusCode) {
      case 200:
      case 201:
        final responseJson = jsonDecode(response.body);
        if (kDebugMode) {
          print("Response ${response.statusCode}: $responseJson");
        }
        if (responseJson is Map) {
          return Map<String, dynamic>.from(responseJson);
        }
        return responseJson;

      case 400:
        throw BadRequestException(response.body.toString());

      case 401:
        throw UnauthorisedException("Unauthorized: ${response.body}");

      case 403:
        throw UnauthorisedException("Forbidden: ${response.body}");

      case 404:
        throw FetchNotFoundException("API not found: ${response.body}");

      case 422:
        throw BadRequestException("Validation Error: ${response.body}");

      case 500:
        throw FetchDataException("Internal Server Error: ${response.body}");

      default:
        throw FetchDataException(
          "Error occurred while communicating with server. "
              "Status Code: ${response.statusCode}, Response: ${response.body}",
        );
    }
  }
}
