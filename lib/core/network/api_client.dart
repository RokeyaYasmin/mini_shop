import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import '../constants/api_constants.dart';

class ApiClient {
  ApiClient({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity(),
      dio = Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
        ),
      ) {
    dio.interceptors.add(InterceptorsWrapper(onRequest: _onRequest));
  }

  final Dio dio;
  final Connectivity _connectivity;

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final List<ConnectivityResult> result = await _connectivity
        .checkConnectivity();
    if (result.every((ConnectivityResult r) => r == ConnectivityResult.none)) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      );
      return;
    }
    handler.next(options);
  }
}
