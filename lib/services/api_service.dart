import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/franchise.dart';
import '../models/franchise_form.dart';
import '../models/application.dart';
import '../models/calculation.dart';
import '../models/favorite.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3000/api';
  
  static Map<String, String> _getHeaders(String? token) {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Аутентификация
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['error'] ?? 'Ошибка авторизации: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>> register(String email, String password, String name, String username) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'name': name,
        'username': username
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['error'] ?? 'Ошибка регистрации');
    }
  }

  // Модератор - Франшизы
  static Future<List<Franchise>> getModeratorFranchises(String? token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/moderator/franchises'),
      headers: _getHeaders(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Franchise.fromJson(json)).toList();
    } else {
      throw Exception('Ошибка загрузки франшиз: ${response.statusCode}');
    }
  }

  static Future<Franchise> createFranchise(Map<String, dynamic> data, String? token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/moderator/franchises'),
      headers: _getHeaders(token),
      body: jsonEncode(data),
    );

    if (response.statusCode == 201) {
      return Franchise.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Ошибка создания франшизы: ${response.statusCode}');
    }
  }

  static Future<Franchise> updateFranchise(int id, Map<String, dynamic> data, String? token) async {
    final response = await http.put(
      Uri.parse('$baseUrl/moderator/franchises/$id'),
      headers: _getHeaders(token),
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return Franchise.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Ошибка обновления франшизы: ${response.statusCode}');
    }
  }

  static Future<FranchiseForm> createForm(int franchiseId, Map<String, dynamic> data, String? token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/moderator/franchises/$franchiseId/forms'),
      headers: _getHeaders(token),
      body: jsonEncode(data),
    );

    if (response.statusCode == 201) {
      return FranchiseForm.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Ошибка создания формы: ${response.statusCode}');
    }
  }

  // Модератор - Заявки
  static Future<List<FranchiseApplication>> getModeratorApplications(String? token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/moderator/applications'),
      headers: _getHeaders(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => FranchiseApplication.fromJson(json)).toList();
    } else {
      throw Exception('Ошибка загрузки заявок: ${response.statusCode}');
    }
  }

  // ДОБАВЛЕННЫЙ МЕТОД для провайдера
  static Future<List<dynamic>> getApplications(String? token) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/applications'),
        headers: _getHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['applications'] ?? [];
      } else {
        throw Exception('Failed to load applications: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load applications: $e');
    }
  }

  // ОБНОВЛЕННЫЙ МЕТОД для соответствия провайдеру
  static Future<FranchiseApplication> updateApplicationStatus(
    int id, 
    String status, 
    String? note, 
    int updatedBy, // Добавлен недостающий параметр
    String? token
  ) async {
    
    final response = await http.put(
      Uri.parse('$baseUrl/moderator/applications/$id'),
      headers: _getHeaders(token),
      body: jsonEncode({
        'status': status,
        'message': note,
        'updatedBy': updatedBy, // Добавлено в запрос
      }),
    );

    if (response.statusCode == 200) {
      return FranchiseApplication.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Ошибка обновления заявки: ${response.statusCode}');
    }
  }

  // Пользователь - Франшизы
  static Future<List<Franchise>> getRecommendedFranchises(String? token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/user/franchises/recommended'),
      headers: _getHeaders(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Franchise.fromJson(json)).toList();
    } else {
      throw Exception('Ошибка загрузки рекомендуемых франшиз: ${response.statusCode}');
    }
  }

  static Future<List<Franchise>> getFranchises({Map<String, dynamic>? filters, String? token}) async {
    String url = '$baseUrl/user/franchises';
    if (filters != null && filters.isNotEmpty) {
      final params = filters.entries.where((e) => e.value != null).map((e) => '${e.key}=${e.value}').join('&');
      if (params.isNotEmpty) {
        url += '?$params';
      }
    }

    final response = await http.get(
      Uri.parse(url),
      headers: _getHeaders(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Franchise.fromJson(json)).toList();
    } else {
      throw Exception('Ошибка загрузки франшиз: ${response.statusCode}');
    }
  }

  // Пользователь - Избранное
  static Future<UserFranchiseFavorite> addToFavorites(int franchiseId, String? token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/user/favorites'),
      headers: _getHeaders(token),
      body: jsonEncode({'franchiseId': franchiseId}),
    );

    if (response.statusCode == 201) {
      return UserFranchiseFavorite.fromJson(jsonDecode(response.body));
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['error'] ?? 'Ошибка добавления в избранное');
    }
  }

  static Future<void> removeFromFavorites(int franchiseId, String? token) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/user/favorites/$franchiseId'),
      headers: _getHeaders(token),
    );

    if (response.statusCode != 204) {
      final error = jsonDecode(response.body);
      throw Exception(error['error'] ?? 'Ошибка удаления из избранного');
    }
  }

  static Future<List<UserFranchiseFavorite>> getFavorites(String? token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/user/favorites'),
      headers: _getHeaders(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => UserFranchiseFavorite.fromJson(json)).toList();
    } else {
      throw Exception('Ошибка загрузки избранного: ${response.statusCode}');
    }
  }

  // Пользователь - Расчеты
  static Future<CalculationHistory> saveCalculation(Map<String, dynamic> data, String? token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/user/calculations'),
      headers: _getHeaders(token),
      body: jsonEncode(data),
    );

    if (response.statusCode == 201) {
      return CalculationHistory.fromJson(jsonDecode(response.body));
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['error'] ?? 'Ошибка сохранения расчета');
    }
  }

  static Future<List<CalculationHistory>> getCalculations(String? token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/user/calculations'),
      headers: _getHeaders(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => CalculationHistory.fromJson(json)).toList();
    } else {
      throw Exception('Ошибка загрузки расчетов: ${response.statusCode}');
    }
  }

  static Future<void> deleteCalculation(int id, String? token) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/user/calculations/$id'),
      headers: _getHeaders(token),
    );

    if (response.statusCode != 204) {
      final error = jsonDecode(response.body);
      throw Exception(error['error'] ?? 'Ошибка удаления расчета');
    }
  }

  // Пользователь - Заявки
  static Future<FranchiseApplication> submitApplication(int franchiseId, String? token) async {
    final response = await http.post(
      Uri.parse('$baseUrl/user/applications'),
      headers: _getHeaders(token),
      body: jsonEncode({'franchiseId': franchiseId}),
    );

    if (response.statusCode == 201) {
      return FranchiseApplication.fromJson(jsonDecode(response.body));
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['error'] ?? 'Ошибка подачи заявки');
    }
  }

  static Future<List<FranchiseApplication>> getUserApplications(String? token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/user/applications'),
      headers: _getHeaders(token),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => FranchiseApplication.fromJson(json)).toList();
    } else {
      throw Exception('Ошибка загрузки заявок: ${response.statusCode}');
    }
  }

  // ДОПОЛНИТЕЛЬНЫЕ МЕТОДЫ для работы с провайдерами
  
  // Упрощенная версия createFranchise для провайдера
  static Future<void> createFranchiseSimple(String name, String description, String? token) async {
    await createFranchise({
      'name': name,
      'description': description,
    }, token);
  }

  // Упрощенная версия updateFranchise для провайдера
  static Future<void> updateFranchiseSimple(int id, String name, String description, String? token) async {
    await updateFranchise(id, {
      'name': name,
      'description': description,
    }, token);
  }

  // Упрощенная версия createForm для провайдера
  static Future<void> createFormSimple(int franchiseId, String formName, String formDescription, String? token) async {
    await createForm(franchiseId, {
      'name': formName,
      'description': formDescription,
    }, token);
  }
}