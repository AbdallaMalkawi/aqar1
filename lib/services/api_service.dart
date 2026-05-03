import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import '../utils/router.dart';

const _storage = FlutterSecureStorage();

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal() { _init(); }

  late final Dio dio;

  static const String baseUrl = 'https://your-api-url.com/api';

  void _init() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      ),
    );
    dio.interceptors.add(_AqarInterceptor());
  }
}

class _AqarInterceptor extends Interceptor {
  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.read(key: 'jwt_token');
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    handler.next(response);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      await _storage.delete(key: 'jwt_token');
      await _storage.delete(key: 'user_role');
      appRouter.go('/login');
    }
    handler.next(err);
  }
}

// ─── TOKEN HELPERS ────────────────────────────────────────────
Future<void> saveToken(String token) async {
  await _storage.write(key: 'jwt_token', value: token);
  // Parse role from JWT payload
  final role = _getRoleFromJwt(token);
  if (role != null) {
    await _storage.write(key: 'user_role', value: role);
  }
}

Future<void> clearToken() async {
  await _storage.delete(key: 'jwt_token');
  await _storage.delete(key: 'user_role');
}

Future<String?> getToken() async => await _storage.read(key: 'jwt_token');

Future<String> getUserRole() async {
  final role = await _storage.read(key: 'user_role');
  return role ?? 'USER';
}

/// Decodes JWT payload and extracts the role field.
/// JWT structure: header.payload.signature (base64url encoded)
String? _getRoleFromJwt(String token) {
  try {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    // Base64url decode the payload
    String payload = parts[1];
    // Add padding if needed
    payload += '=' * (4 - payload.length % 4);
    final decoded = utf8.decode(base64Url.decode(payload));
    final map = json.decode(decoded) as Map<String, dynamic>;
    // Common JWT role fields: 'role', 'roles', 'authorities'
    return (map['role'] ?? map['roles']?[0] ?? map['authority'] ?? 'USER').toString().toUpperCase();
  } catch (_) {
    return null;
  }
}

final apiService = ApiService();
