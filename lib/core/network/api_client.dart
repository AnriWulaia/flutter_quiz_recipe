import 'dart:io';

import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import 'app_exception.dart';

class ApiClient {
  ApiClient(this._dio);

  factory ApiClient.create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: const <String, Object>{
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      LogInterceptor(requestBody: false, responseBody: false, error: true),
    );

    return ApiClient(dio);
  }

  final Dio _dio;

  Future<Map<String, dynamic>> getJson(String path) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(path);
      final data = response.data;
      if (data == null) {
        throw const ServerException('Empty response from the server.');
      }
      return data;
    } on DioException catch (error) {
      throw _mapDioException(error);
    } on SocketException {
      throw const NetworkException('No internet connection.');
    } catch (error) {
      throw UnknownException(error.toString());
    }
  }

  AppException _mapDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException('The request timed out.');
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 404) {
          return const NotFoundException('The requested recipe was not found.');
        }
        return ServerException(
          'Server error${statusCode == null ? '' : ' ($statusCode)'}.',
        );
      case DioExceptionType.connectionError:
        return const NetworkException('Unable to reach the server.');
      default:
        return UnknownException(error.message ?? 'Unexpected error occurred.');
    }
  }
}
