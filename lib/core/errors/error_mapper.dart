import 'dart:io';

import 'package:dio/dio.dart';

import 'failure.dart';

Failure mapErrorToFailure(Object error) {
  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        return ServerFailure(error.response?.statusCode);
      default:
        if (error.error is SocketException) {
          return const NetworkFailure();
        }
        return const UnknownFailure();
    }
  }
  if (error is SocketException) {
    return const NetworkFailure();
  }
  return const UnknownFailure();
}
