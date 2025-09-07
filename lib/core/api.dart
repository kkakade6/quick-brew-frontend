import 'package:dio/dio.dart';
import 'config.dart';

Dio buildDio() {
  return Dio(BaseOptions(
    baseUrl: '${AppConfig.baseUrl}/v1',
    connectTimeout: const Duration(seconds: 20),
    receiveTimeout: const Duration(seconds: 25),
    sendTimeout: const Duration(seconds: 20),
    headers: {'Accept': 'application/json'},
  ));
}
