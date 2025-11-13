import 'franchise_form.dart';

class CalculationHistory {
  final int id;
  final int userId;
  final int formId;
  final Map<String, dynamic> data;
  final String? result;
  final DateTime createdAt;
  final FranchiseForm form;

  CalculationHistory({
    required this.id,
    required this.userId,
    required this.formId,
    required this.data,
    this.result,
    required this.createdAt,
    required this.form,
  });

  factory CalculationHistory.fromJson(Map<String, dynamic> json) {
    return CalculationHistory(
      id: json['id'],
      userId: json['userId'],
      formId: json['formId'],
      data: Map<String, dynamic>.from(json['data']),
      result: json['result'],
      createdAt: DateTime.parse(json['createdAt']),
      form: FranchiseForm.fromJson(json['form']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'formId': formId,
      'data': data,
      'result': result,
    };
  }
}