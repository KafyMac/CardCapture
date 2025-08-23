class VisitingCardModel {
  final int? id;
  final String? name;
  final String? phoneNumber;
  final String? email;
  final String? company;
  final String? designation;
  final String? address;
  final String? website;
  final String rawText;
  final String imagePath;
  final DateTime createdAt;

  VisitingCardModel({
    this.id,
    this.name,
    this.phoneNumber,
    this.email,
    this.company,
    this.designation,
    this.address,
    this.website,
    required this.rawText,
    required this.imagePath,
    required this.createdAt,
  });

  // Convert from Map (for database operations)
  factory VisitingCardModel.fromMap(Map<String, dynamic> map) {
    return VisitingCardModel(
      id: map['id'],
      name: map['name'],
      phoneNumber: map['phone_number'],
      email: map['email'],
      company: map['company'],
      designation: map['designation'],
      address: map['address'],
      website: map['website'],
      rawText: map['raw_text'] ?? '',
      imagePath: map['image_path'] ?? '',
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  // Convert to Map (for database operations)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone_number': phoneNumber,
      'email': email,
      'company': company,
      'designation': designation,
      'address': address,
      'website': website,
      'raw_text': rawText,
      'image_path': imagePath,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Copy with method for updates
  VisitingCardModel copyWith({
    int? id,
    String? name,
    String? phoneNumber,
    String? email,
    String? company,
    String? designation,
    String? address,
    String? website,
    String? rawText,
    String? imagePath,
    DateTime? createdAt,
  }) {
    return VisitingCardModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      company: company ?? this.company,
      designation: designation ?? this.designation,
      address: address ?? this.address,
      website: website ?? this.website,
      rawText: rawText ?? this.rawText,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'VisitingCardModel{id: $id, name: $name, phoneNumber: $phoneNumber, email: $email, company: $company}';
  }
}
