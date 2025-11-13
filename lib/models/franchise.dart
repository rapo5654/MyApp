import 'franchise_form.dart';
import 'user.dart';

class Franchise {
  final int id;
  final String name;
  final String? description;
  final List<String> images;
  final double investment;
  final String format;
  final String conditions;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final User? creator;
  final List<FranchiseForm>? forms;

  Franchise({
    required this.id,
    required this.name,
    this.description,
    required this.images,
    required this.investment,
    required this.format,
    required this.conditions,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.creator,
    this.forms,
  });

  factory Franchise.fromJson(Map<String, dynamic> json) {
    return Franchise(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      images: List<String>.from(json['images'] ?? []),
      investment: (json['investment'] as num).toDouble(),
      format: json['format'],
      conditions: json['conditions'],
      isActive: json['isActive'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      creator: json['creator'] != null ? User.fromJson(json['creator']) : null,
      forms: json['forms'] != null 
          ? (json['forms'] as List).map((form) => FranchiseForm.fromJson(form)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'images': images,
      'investment': investment,
      'format': format,
      'conditions': conditions,
    };
  }
}