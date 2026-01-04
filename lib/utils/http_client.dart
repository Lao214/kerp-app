import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HttpClient {
  // Android 模拟器用 10.0.2.2，真机用局域网 IP
  static const String baseUrl = 'http://10.0.2.2:8727';

  static final Dio _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 3),
    headers: {
      'Content-Type': 'application/json', // 显式声明 JSON
    },
  ));

  static Future<void> init() async {
    _dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('kerp-token');

          // 🔥 修复点：Key 必须是 kerp-token
          if (token != null && token.isNotEmpty) {
            options.headers['kerp-token'] = token;
          }

          return handler.next(options);
        },
        onResponse: (response, handler) {
          // 业务状态码拦截
          if (response.data != null && response.data is Map) {
            int code = response.data['code'];
            if (code != 200) {
              // 如果 Token 失效 (假设后端 401 代表失效)
              if (code == 401) {
                // 这里可以加一个跳转回登录页的逻辑
                print("Token 失效，请重新登录");
              }
              return handler.reject(DioException(
                  requestOptions: response.requestOptions,
                  error: response.data['message'] ?? '未知错误',
                  type: DioExceptionType.badResponse
              ));
            }
          }
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          print("❌ 请求报错: ${e.message}");
          return handler.next(e);
        }
    ));
  }

  static Dio get instance => _dio;
}