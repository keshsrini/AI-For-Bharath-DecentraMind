import 'package:dio/dio.dart';
import '../constants/app_constants.dart';

class DioClient {
  late final Dio _dio;
  
  DioClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.awsApiGatewayUrl,
        connectTimeout: const Duration(milliseconds: AppConstants.connectionTimeout),
        receiveTimeout: const Duration(milliseconds: AppConstants.receiveTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));
    
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token if available
          final token = await _getAuthToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          // Retry logic for network errors
          if (error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.receiveTimeout) {
            return handler.resolve(await _retry(error.requestOptions));
          }
          return handler.next(error);
        },
      ),
    );
  }
  
  Dio get dio => _dio;
  
  Future<String?> _getAuthToken() async {
    // TODO: Get token from Supabase auth
    return null;
  }
  
  Future<Response> _retry(RequestOptions requestOptions) async {
    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    
    return _dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }
  
  // AWS Lambda invocation methods
  Future<Response> invokeTranscribe(String audioUrl, String languageCode) async {
    return await _dio.post('/transcribe', data: {
      'audioUrl': audioUrl,
      'languageCode': languageCode,
    });
  }
  
  Future<Response> invokeTranslate(String text, String sourceLang, String targetLang) async {
    return await _dio.post('/translate', data: {
      'text': text,
      'sourceLang': sourceLang,
      'targetLang': targetLang,
    });
  }
  
  Future<Response> invokeComplaintRouting(Map<String, dynamic> complaintData) async {
    return await _dio.post('/route-complaint', data: complaintData);
  }
}
