import 'package:flutter/foundation.dart';
import '../models/franchise.dart';
import '../models/franchise_form.dart';
import '../services/api_service.dart';

class FranchiseProvider with ChangeNotifier {
  List<Franchise> _franchises = [];
  bool _isLoading = false;
  String? _error;
  String? _token; // Добавляем хранение токена

  List<Franchise> get franchises => _franchises;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Метод для установки токена
  void setToken(String token) {
    _token = token;
  }

  Future<void> fetchFranchises() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Передаем токен в метод
      _franchises = await ApiService.getFranchises(token: _token);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createFranchise(Franchise franchise) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Передаем данные и токен
      final newFranchise = await ApiService.createFranchise(
        franchise.toJson(), 
        _token
      );
      _franchises.add(newFranchise);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateFranchise(int id, Franchise franchise) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Передаем ID, данные и токен
      final updatedFranchise = await ApiService.updateFranchise(
        id, 
        franchise.toJson(), 
        _token
      );
      final index = _franchises.indexWhere((f) => f.id == id);
      if (index != -1) {
        _franchises[index] = updatedFranchise;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> createForm(int franchiseId, FranchiseForm form) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Передаем franchiseId, данные и токен
      await ApiService.createForm(
        franchiseId, 
        form.toJson(), 
        _token
      );
      // Обновляем список франшиз после создания формы
      await fetchFranchises();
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