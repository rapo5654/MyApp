import 'package:flutter/foundation.dart';
import '../models/favorite.dart';
import '../services/api_service.dart';
import '/models/franchise.dart';

class UserFranchiseProvider with ChangeNotifier {
  List<Franchise> _recommendedFranchises = [];
  List<Franchise> _franchises = [];
  List<UserFranchiseFavorite> _favorites = [];
  bool _isLoading = false;
  String? _error;

  List<Franchise> get recommendedFranchises => _recommendedFranchises;
  List<Franchise> get franchises => _franchises;
  List<UserFranchiseFavorite> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchRecommendedFranchises({String? token}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _recommendedFranchises = await ApiService.getRecommendedFranchises(token);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchFranchises({Map<String, dynamic>? filters, String? token}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _franchises = await ApiService.getFranchises(filters: filters, token: token);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addToFavorites(int franchiseId, String? token) async {
    try {
      final favorite = await ApiService.addToFavorites(franchiseId, token);
      _favorites.add(favorite);
      notifyListeners();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> removeFromFavorites(int franchiseId, String? token) async {
    try {
      await ApiService.removeFromFavorites(franchiseId, token);
      _favorites.removeWhere((fav) => fav.franchiseId == franchiseId);
      notifyListeners();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> fetchFavorites({String? token}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _favorites = await ApiService.getFavorites(token);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool isFavorite(int franchiseId) {
    return _favorites.any((fav) => fav.franchiseId == franchiseId);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}