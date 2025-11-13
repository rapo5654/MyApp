import 'package:flutter/foundation.dart';
import '../models/application.dart';
import '../services/api_service.dart';

class UserApplicationProvider with ChangeNotifier {
  List<FranchiseApplication> _applications = [];
  bool _isLoading = false;
  String? _error;

  List<FranchiseApplication> get applications => _applications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchApplications({String? token}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _applications = await ApiService.getUserApplications(token);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> submitApplication(int franchiseId, {String? token}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final application = await ApiService.submitApplication(franchiseId, token);
      _applications.insert(0, application);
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