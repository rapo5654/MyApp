import 'package:flutter/foundation.dart';
import '../models/application.dart';
import '../services/api_service.dart';

class ApplicationProvider with ChangeNotifier {
  List<FranchiseApplication> _applications = [];
  bool _isLoading = false;
  String? _error;
  String? _token; // Добавляем хранение токена

  List<FranchiseApplication> get applications => _applications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Метод для установки токена
  void setToken(String token) {
    _token = token;
  }

  Future<void> fetchApplications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Используем правильный метод из ApiService
      final List<dynamic> response = await ApiService.getApplications(_token);
      
      // Преобразуем dynamic в FranchiseApplication
      _applications = response.map((item) {
        if (item is Map<String, dynamic>) {
          return FranchiseApplication.fromJson(item);
        } else {
          throw Exception('Invalid application data format');
        }
      }).toList().cast<FranchiseApplication>();
      
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateApplicationStatus(
    int id, 
    String status, 
    String? message,
    int updatedBy, // Добавляем обязательный параметр
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedApplication = await ApiService.updateApplicationStatus(
        id, 
        status, 
        message,
        updatedBy, // Передаем ID пользователя, который обновляет заявку
        _token,
      );
      
      final index = _applications.indexWhere((app) => app.id == id);
      if (index != -1) {
        _applications[index] = updatedApplication;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}