import 'package:flutter/foundation.dart';
import '../models/calculation.dart';
import '../services/api_service.dart';

class CalculationProvider with ChangeNotifier {
  List<CalculationHistory> _calculations = [];
  bool _isLoading = false;
  String? _error;

  List<CalculationHistory> get calculations => _calculations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCalculations({String? token}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _calculations = await ApiService.getCalculations(token);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveCalculation(CalculationHistory calculation, {String? token}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final savedCalculation = await ApiService.saveCalculation(calculation.toJson(), token);
      _calculations.insert(0, savedCalculation);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteCalculation(int id, {String? token}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await ApiService.deleteCalculation(id, token);
      _calculations.removeWhere((calc) => calc.id == id);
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