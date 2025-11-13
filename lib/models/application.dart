import 'user.dart';
import 'franchise.dart';

class FranchiseApplication {
  final int id;
  final int userId;
  final int franchiseId;
  final String status;
  final String? message;
  final DateTime createdAt;
  final DateTime updatedAt;
  final User user;
  final Franchise franchise;

  FranchiseApplication({
    required this.id,
    required this.userId,
    required this.franchiseId,
    required this.status,
    this.message,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
    required this.franchise,
  });

  factory FranchiseApplication.fromJson(Map<String, dynamic> json) {
    return FranchiseApplication(
      id: json['id'],
      userId: json['userId'],
      franchiseId: json['franchiseId'],
      status: json['status'],
      message: json['message'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      user: User.fromJson(json['user']),
      franchise: Franchise.fromJson(json['franchise']),
    );
  }

  String get statusText {
    switch (status) {
      case 'PENDING':
        return 'На рассмотрении';
      case 'APPROVED':
        return 'Одобрена';
      case 'REJECTED':
        return 'Отклонена';
      default:
        return status;
    }
  }
}