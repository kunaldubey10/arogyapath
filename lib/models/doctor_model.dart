import 'package:equatable/equatable.dart';

/// Doctor profile for consultation
class DoctorModel extends Equatable {
  final String id;
  final String name;
  final String specialization;
  final String qualification;    // e.g. "MBBS, MD"
  final int experienceYears;
  final double rating;
  final int totalReviews;
  final String? profileImageUrl;
  final double consultationFee;  // in INR
  final bool isAvailableNow;
  final String? hospital;
  final String? location;
  final List<String> languages;  // Languages doctor speaks
  final List<TimeSlot> availableSlots;
  final String about;
  final List<String> specialties; // sub-specialties

  const DoctorModel({
    required this.id,
    required this.name,
    required this.specialization,
    required this.qualification,
    required this.experienceYears,
    required this.rating,
    required this.totalReviews,
    this.profileImageUrl,
    required this.consultationFee,
    this.isAvailableNow = false,
    this.hospital,
    this.location,
    this.languages = const ['Hindi', 'English'],
    this.availableSlots = const [],
    this.about = '',
    this.specialties = const [],
  });

  String get displayFee => '₹${consultationFee.toStringAsFixed(0)}';
  String get displayExperience => '$experienceYears yrs exp';
  String get ratingText => rating.toStringAsFixed(1);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'specialization': specialization,
    'qualification': qualification,
    'experienceYears': experienceYears,
    'rating': rating,
    'totalReviews': totalReviews,
    'profileImageUrl': profileImageUrl,
    'consultationFee': consultationFee,
    'isAvailableNow': isAvailableNow,
    'hospital': hospital,
    'location': location,
    'languages': languages,
    'about': about,
    'specialties': specialties,
  };

  factory DoctorModel.fromJson(Map<String, dynamic> json) => DoctorModel(
    id: json['id'],
    name: json['name'],
    specialization: json['specialization'],
    qualification: json['qualification'],
    experienceYears: json['experienceYears'],
    rating: (json['rating'] as num).toDouble(),
    totalReviews: json['totalReviews'],
    profileImageUrl: json['profileImageUrl'],
    consultationFee: (json['consultationFee'] as num).toDouble(),
    isAvailableNow: json['isAvailableNow'] ?? false,
    hospital: json['hospital'],
    location: json['location'],
    languages: List<String>.from(json['languages'] ?? ['Hindi', 'English']),
    about: json['about'] ?? '',
    specialties: List<String>.from(json['specialties'] ?? []),
  );

  @override
  List<Object?> get props => [id, name, specialization];
}

/// Represents a doctor's available time slot
class TimeSlot extends Equatable {
  final DateTime dateTime;
  final bool isBooked;
  final String displayTime; // e.g. "10:30 AM"

  const TimeSlot({
    required this.dateTime,
    this.isBooked = false,
    required this.displayTime,
  });

  @override
  List<Object?> get props => [dateTime];
}
