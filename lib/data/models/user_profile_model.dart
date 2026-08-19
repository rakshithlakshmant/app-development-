class UserProfile {
  final String id;
  final String name;
  final int age;
  final String gender;
  final String bloodGroup;
  final List<String> allergies;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String emergencyContactRelation;
  final List<String> chronicConditions;
  final String relationship; // 'Self', 'Mom', 'Dad', 'Child', 'Other'

  UserProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.bloodGroup,
    required this.allergies,
    required this.emergencyContactName,
    required this.emergencyContactPhone,
    required this.emergencyContactRelation,
    required this.chronicConditions,
    this.relationship = 'Self',
  });

  UserProfile copyWith({
    String? id,
    String? name,
    int? age,
    String? gender,
    String? bloodGroup,
    List<String>? allergies,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? emergencyContactRelation,
    List<String>? chronicConditions,
    String? relationship,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      allergies: allergies ?? this.allergies,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
      emergencyContactRelation: emergencyContactRelation ?? this.emergencyContactRelation,
      chronicConditions: chronicConditions ?? this.chronicConditions,
      relationship: relationship ?? this.relationship,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'age': age,
        'gender': gender,
        'bloodGroup': bloodGroup,
        'allergies': allergies,
        'emergencyContactName': emergencyContactName,
        'emergencyContactPhone': emergencyContactPhone,
        'emergencyContactRelation': emergencyContactRelation,
        'chronicConditions': chronicConditions,
        'relationship': relationship,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as String? ?? 'user_default',
        name: json['name'] as String? ?? 'Aarav Sharma',
        age: json['age'] as int? ?? 32,
        gender: json['gender'] as String? ?? 'Male',
        bloodGroup: json['bloodGroup'] as String? ?? 'O+',
        allergies: List<String>.from(json['allergies'] ?? []),
        emergencyContactName: json['emergencyContactName'] as String? ?? 'Priya Sharma',
        emergencyContactPhone: json['emergencyContactPhone'] as String? ?? '+91 98765 43210',
        emergencyContactRelation: json['emergencyContactRelation'] as String? ?? 'Spouse',
        chronicConditions: List<String>.from(json['chronicConditions'] ?? []),
        relationship: json['relationship'] as String? ?? 'Self',
      );
}
