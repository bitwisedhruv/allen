import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiDioClient {
  late final Dio dio;

  GeminiDioClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://generativelanguage.googleapis.com/v1beta',
        headers: {'Content-Type': 'application/json'},
        queryParameters: {'key': dotenv.env['GEMINI_API_KEY']},
      ),
    );

    dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  }
}
