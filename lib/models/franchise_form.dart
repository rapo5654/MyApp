
class FranchiseForm {
  final int id;
  final String name;
  final String? fileUrl;
  final int franchiseId;
  final int creatorId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<FormField> fields;

  FranchiseForm({
    required this.id,
    required this.name,
    this.fileUrl,
    required this.franchiseId,
    required this.creatorId,
    required this.createdAt,
    required this.updatedAt,
    required this.fields,
  });

  factory FranchiseForm.fromJson(Map<String, dynamic> json) {
    return FranchiseForm(
      id: json['id'],
      name: json['name'],
      fileUrl: json['fileUrl'],
      franchiseId: json['franchiseId'],
      creatorId: json['creatorId'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      fields: (json['fields'] as List)
          .map((field) => FormField.fromJson(field))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'franchiseId': franchiseId,
      'fields': fields.map((field) => field.toJson()).toList(),
    };
  }
}

class FormField {
  final int id;
  final String name;
  final String cell;
  final int formId;

  FormField({
    required this.id,
    required this.name,
    required this.cell,
    required this.formId,
  });

  factory FormField.fromJson(Map<String, dynamic> json) {
    return FormField(
      id: json['id'],
      name: json['name'],
      cell: json['cell'],
      formId: json['formId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'cell': cell,
    };
  }
}