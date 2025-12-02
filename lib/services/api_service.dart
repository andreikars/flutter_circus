import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/api_response.dart';
import '../models/user.dart';
import '../models/program.dart';
import '../models/ticket.dart';
import '../models/employee.dart';

class ApiService {
  static const String defaultBaseUrl = 'http://172.20.10.9:8080/api';
  static const String baseUrlKey = 'backend_base_url';
  
  // Singleton pattern
  static ApiService? _instance;
  static ApiService get instance {
    _instance ??= ApiService._internal();
    return _instance!;
  }
  
  ApiService._internal();
  
  Dio? _dio;
  static CookieJar? _cookieJar;
  static bool _initializing = false;

  Future<String> _getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString(baseUrlKey);
    if (savedUrl != null && savedUrl.isNotEmpty) {
      String url = savedUrl.trim();
      // Убеждаемся, что URL заканчивается на /api
      if (url.endsWith('/api')) {
        return url;
      } else if (url.endsWith('/')) {
        return '${url}api';
      } else {
        return '$url/api';
      }
    }
    return defaultBaseUrl;
  }

  Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    // Нормализуем URL: убираем /api если есть, добавляем протокол если нет
    String urlToSave = url.trim();
    
    // Убираем /api если есть
    if (urlToSave.endsWith('/api')) {
      urlToSave = urlToSave.substring(0, urlToSave.length - 4);
    }
    // Убираем завершающий слэш
    if (urlToSave.endsWith('/')) {
      urlToSave = urlToSave.substring(0, urlToSave.length - 1);
    }
    
    // Сохраняем нормализованный URL
    await prefs.setString(baseUrlKey, urlToSave);
    
    // Сбрасываем Dio и флаг инициализации, чтобы он переинициализировался с новым URL
    _dio = null;
    _initializing = false;
  }

  Future<String> getSavedBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(baseUrlKey) ?? '';
  }

  Future<Dio> _getDio() async {
    if (_dio != null) {
      return _dio!;
    }

    if (_initializing) {
      // Ждем, пока инициализация завершится
      while (_dio == null) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
      return _dio!;
    }

    _initializing = true;

    // Используем MemoryCookieJar вместо PersistCookieJar
    // Это не требует доступа к файловой системе
    if (_cookieJar == null) {
      _cookieJar = CookieJar();
    }

    final baseUrl = await _getBaseUrl();
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    _dio!.interceptors.add(CookieManager(_cookieJar!));
    _initializing = false;

    return _dio!;
  }

  Future<ApiResponse<T>> _request<T>(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
    T Function(dynamic)? fromJson,
  }) async {
    try {
      final dio = await _getDio();
      Response response;
      switch (method.toUpperCase()) {
        case 'GET':
          response = await dio.get(endpoint);
          break;
        case 'POST':
          response = await dio.post(endpoint, data: body);
          break;
        case 'PUT':
          response = await dio.put(endpoint, data: body);
          break;
        case 'DELETE':
          response = await dio.delete(endpoint);
          break;
        default:
          throw Exception('Unsupported HTTP method');
      }

      if (response.statusCode == 401) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('user');
      }

      final json = response.data;
      return ApiResponse.fromJson(
        json as Map<String, dynamic>,
        fromJson,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('user');
      }
      return ApiResponse<T>(
        success: false,
        message: e.response?.data?['message'] ?? 'Ошибка запроса',
      );
    } catch (e) {
      return ApiResponse<T>(
        success: false,
        message: 'Ошибка подключения: ${e.toString()}',
      );
    }
  }

  // Auth API
  Future<ApiResponse<Map<String, dynamic>>> login(
    String username,
    String password,
  ) async {
    return await _request<Map<String, dynamic>>(
      'POST',
      '/auth/login',
      body: {'username': username, 'password': password},
      fromJson: (data) => data as Map<String, dynamic>,
    );
  }

  Future<ApiResponse<void>> logout() async {
    return await _request<void>('POST', '/auth/logout');
  }

  Future<ApiResponse<User>> getCurrentUser() async {
    return await _request<User>(
      'GET',
      '/auth/me',
      fromJson: (data) => User.fromJson(data as Map<String, dynamic>),
    );
  }

  // Registration API
  Future<ApiResponse<void>> registerClient(Map<String, dynamic> data) async {
    return await _request<void>('POST', '/register/client', body: data);
  }

  Future<ApiResponse<void>> registerEmployee(Map<String, dynamic> data) async {
    return await _request<void>('POST', '/register/employee', body: data);
  }

  // Program API
  Future<ApiResponse<List<Program>>> getAllPrograms() async {
    return await _request<List<Program>>(
      'GET',
      '/programs',
      fromJson: (data) => (data as List)
          .map((item) => Program.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<ApiResponse<Program>> getProgram(int id) async {
    return await _request<Program>(
      'GET',
      '/programs/$id',
      fromJson: (data) => Program.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<Program>> createProgram(Map<String, dynamic> program) async {
    return await _request<Program>(
      'POST',
      '/programs',
      body: program,
      fromJson: (data) => Program.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<Program>> updateProgram(
    int id,
    Map<String, dynamic> program,
  ) async {
    return await _request<Program>(
      'PUT',
      '/programs/$id',
      body: program,
      fromJson: (data) => Program.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<void>> deleteProgram(int id) async {
    return await _request<void>('DELETE', '/programs/$id');
  }

  Future<ApiResponse<Program>> addTickets(int id, int count) async {
    return await _request<Program>(
      'PUT',
      '/programs/$id/tickets/add',
      body: {'count': count},
      fromJson: (data) => Program.fromJson(data as Map<String, dynamic>),
    );
  }

  // Ticket API
  Future<ApiResponse<Ticket>> buyTicket(int programId) async {
    return await _request<Ticket>(
      'POST',
      '/tickets/programs/$programId/buy',
      fromJson: (data) => Ticket.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<List<Ticket>>> getMyTickets() async {
    return await _request<List<Ticket>>(
      'GET',
      '/tickets/my',
      fromJson: (data) => (data as List)
          .map((item) => Ticket.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  // Employee API
  Future<ApiResponse<List<Employee>>> getAllEmployees() async {
    return await _request<List<Employee>>(
      'GET',
      '/employees',
      fromJson: (data) => (data as List)
          .map((item) => Employee.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<ApiResponse<void>> deleteEmployee(int id) async {
    return await _request<void>('DELETE', '/employees/$id');
  }

  // User API
  Future<ApiResponse<List<User>>> getAllUsers() async {
    return await _request<List<User>>(
      'GET',
      '/users',
      fromJson: (data) => (data as List)
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<ApiResponse<User>> updateUserRole(int userId, String role) async {
    return await _request<User>(
      'PUT',
      '/users/$userId/role',
      body: {'roleString': role},
      fromJson: (data) => User.fromJson(data as Map<String, dynamic>),
    );
  }

  Future<ApiResponse<void>> deleteUser(int userId) async {
    return await _request<void>('DELETE', '/users/$userId');
  }

  // Home API
  Future<ApiResponse<Map<String, dynamic>>> getHomeData() async {
    return await _request<Map<String, dynamic>>(
      'GET',
      '/home',
      fromJson: (data) => data as Map<String, dynamic>,
    );
  }
}
