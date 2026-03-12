import 'package:equatable/equatable.dart';

/// Patient/User profile model
class UserModel extends Equatable {
  final String id;
  final String name;
  final String mobile;
  final String? email;
  final String? profileImageUrl;
  final int? age;
  final String? gender;        // 'male' | 'female' | 'other'
  final String? bloodGroup;
  final String? address;
  final String? village;
  final String? district;
  final String? state;
  final String language;        // Preferred app language code
  final List<String> allergies;
  final List<String> chronicConditions;
  final List<EmergencyContact> emergencyContacts;
  final bool isProfileComplete;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.mobile,
    this.email,
    this.profileImageUrl,
    this.age,
    this.gender,
    this.bloodGroup,
    this.address,
    this.village,
    this.district,
    this.state,
    this.language = 'en',
    this.allergies = const [],
    this.chronicConditions = const [],
    this.emergencyContacts = const [],
    this.isProfileComplete = false,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Display initials for avatar
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0].substring(0, 2).toUpperCase();
  }

  /// Short location label
  String get locationLabel {
    if (village != null && district != null) return '$village, $district';
    if (district != null && state != null) return '$district, $state';
    return address ?? 'Location not set';
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? profileImageUrl,
    int? age,
    String? gender,
    String? bloodGroup,
    String? address,
    String? village,
    String? district,
    String? state,
    String? language,
    List<String>? allergies,
    List<String>? chronicConditions,
    List<EmergencyContact>? emergencyContacts,
    bool? isProfileComplete,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      mobile: mobile,
      email: email ?? this.email,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      address: address ?? this.address,
      village: village ?? this.village,
      district: district ?? this.district,
      state: state ?? this.state,
      language: language ?? this.language,
      allergies: allergies ?? this.allergies,
      chronicConditions: chronicConditions ?? this.chronicConditions,
      emergencyContacts: emergencyContacts ?? this.emergencyContacts,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'mobile': mobile,
    'email': email,
    'profileImageUrl': profileImageUrl,
    'age': age,
    'gender': gender,
    'bloodGroup': bloodGroup,
    'address': address,
    'village': village,
    'district': district,
    'state': state,
    'language': language,
    'allergies': allergies,
    'chronicConditions': chronicConditions,
    'emergencyContacts': emergencyContacts.map((e) => e.toJson()).toList(),
    'isProfileComplete': isProfileComplete,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    name: json['name'],
    mobile: json['mobile'],
    email: json['email'],
    profileImageUrl: json['profileImageUrl'],
    age: json['age'],
    gender: json['gender'],
    bloodGroup: json['bloodGroup'],
    address: json['address'],
    village: json['village'],
    district: json['district'],
    state: json['state'],
    language: json['language'] ?? 'en',
    allergies: List<String>.from(json['allergies'] ?? []),
    chronicConditions: List<String>.from(json['chronicConditions'] ?? []),
    emergencyContacts: (json['emergencyContacts'] as List? ?? [])
        .map((e) => EmergencyContact.fromJson(e))
        .toList(),
    isProfileComplete: json['isProfileComplete'] ?? false,
    createdAt: DateTime.parse(json['createdAt']),
    updatedAt: DateTime.parse(json['updatedAt']),
  );

  @override
  List<Object?> get props => [id, name, mobile, updatedAt];
}

class EmergencyContact extends Equatable {
  final String name;
  final String mobile;
  final String relation;

  const EmergencyContact({
    required this.name,
    required this.mobile,
    required this.relation,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'mobile': mobile,
    'relation': relation,
  };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      EmergencyContact(
        name: json['name'],
        mobile: json['mobile'],
        relation: json['relation'],
      );

  @override
  List<Object?> get props => [name, mobile];
}
