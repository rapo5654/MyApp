import 'franchise.dart';

class UserFranchiseFavorite {
  final int id;
  final int userId;
  final int franchiseId;
  final Franchise franchise;

  UserFranchiseFavorite({
    required this.id,
    required this.userId,
    required this.franchiseId,
    required this.franchise,
  });

  factory UserFranchiseFavorite.fromJson(Map<String, dynamic> json) {
    return UserFranchiseFavorite(
      id: json['id'],
      userId: json['userId'],
      franchiseId: json['franchiseId'],
      franchise: Franchise.fromJson(json['franchise']),
    );
  }
}