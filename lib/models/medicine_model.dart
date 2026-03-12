import 'package:equatable/equatable.dart';

/// Medicine model for pharmacy inventory and search
class MedicineModel extends Equatable {
  final String id;
  final String name;            // Brand name
  final String genericName;     // Generic/chemical name
  final String manufacturer;
  final String category;        // e.g. Antibiotic, Painkiller
  final String form;            // Tablet, Capsule, Syrup, Injection
  final String strength;        // e.g. "500mg", "10ml"
  final double price;           // MRP in INR
  final bool requiresPrescription;
  final String? imageUrl;
  final List<MedicineAlternative> genericAlternatives;
  final List<String> sideEffects;
  final List<String> usedFor;   // Conditions it treats
  final String? storageInstructions;
  final bool isAvailableNearby;
  final int? availablePharmaciesCount;

  const MedicineModel({
    required this.id,
    required this.name,
    required this.genericName,
    required this.manufacturer,
    required this.category,
    required this.form,
    required this.strength,
    required this.price,
    this.requiresPrescription = false,
    this.imageUrl,
    this.genericAlternatives = const [],
    this.sideEffects = const [],
    this.usedFor = const [],
    this.storageInstructions,
    this.isAvailableNearby = true,
    this.availablePharmaciesCount,
  });

  String get displayPrice => '₹${price.toStringAsFixed(2)}';
  String get fullName => '$name $strength';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'genericName': genericName,
    'manufacturer': manufacturer,
    'category': category,
    'form': form,
    'strength': strength,
    'price': price,
    'requiresPrescription': requiresPrescription,
    'imageUrl': imageUrl,
    'sideEffects': sideEffects,
    'usedFor': usedFor,
    'storageInstructions': storageInstructions,
    'isAvailableNearby': isAvailableNearby,
    'availablePharmaciesCount': availablePharmaciesCount,
  };

  factory MedicineModel.fromJson(Map<String, dynamic> json) => MedicineModel(
    id: json['id'],
    name: json['name'],
    genericName: json['genericName'],
    manufacturer: json['manufacturer'],
    category: json['category'],
    form: json['form'],
    strength: json['strength'],
    price: (json['price'] as num).toDouble(),
    requiresPrescription: json['requiresPrescription'] ?? false,
    imageUrl: json['imageUrl'],
    sideEffects: List<String>.from(json['sideEffects'] ?? []),
    usedFor: List<String>.from(json['usedFor'] ?? []),
    storageInstructions: json['storageInstructions'],
    isAvailableNearby: json['isAvailableNearby'] ?? true,
    availablePharmaciesCount: json['availablePharmaciesCount'],
  );

  @override
  List<Object?> get props => [id, name, genericName];
}

/// Generic alternative for a branded medicine
class MedicineAlternative extends Equatable {
  final String id;
  final String name;
  final String manufacturer;
  final double price;
  final double savingsPercent; // How much cheaper than brand

  const MedicineAlternative({
    required this.id,
    required this.name,
    required this.manufacturer,
    required this.price,
    required this.savingsPercent,
  });

  String get displayPrice => '₹${price.toStringAsFixed(2)}';
  String get savingsLabel =>
      '${savingsPercent.toStringAsFixed(0)}% cheaper';

  @override
  List<Object?> get props => [id];
}

/// Pharmacy model for nearby pharmacy search
class PharmacyModel extends Equatable {
  final String id;
  final String name;
  final String address;
  final String? ownerName;
  final double latitude;
  final double longitude;
  final double distanceKm;
  final bool isOpen;
  final String openHours;     // e.g. "8:00 AM – 9:00 PM"
  final String mobile;
  final double rating;
  final int totalMedicinesInStock;
  final bool homeDelivery;
  final List<String> availableMedicineIds; // IDs of stocked medicines

  const PharmacyModel({
    required this.id,
    required this.name,
    required this.address,
    this.ownerName,
    required this.latitude,
    required this.longitude,
    required this.distanceKm,
    this.isOpen = true,
    this.openHours = '9:00 AM – 9:00 PM',
    required this.mobile,
    this.rating = 4.0,
    this.totalMedicinesInStock = 0,
    this.homeDelivery = false,
    this.availableMedicineIds = const [],
  });

  String get displayDistance => distanceKm < 1
      ? '${(distanceKm * 1000).toInt()}m away'
      : '${distanceKm.toStringAsFixed(1)}km away';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'ownerName': ownerName,
    'latitude': latitude,
    'longitude': longitude,
    'distanceKm': distanceKm,
    'isOpen': isOpen,
    'openHours': openHours,
    'mobile': mobile,
    'rating': rating,
    'totalMedicinesInStock': totalMedicinesInStock,
    'homeDelivery': homeDelivery,
    'availableMedicineIds': availableMedicineIds,
  };

  factory PharmacyModel.fromJson(Map<String, dynamic> json) => PharmacyModel(
    id: json['id'],
    name: json['name'],
    address: json['address'],
    ownerName: json['ownerName'],
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    distanceKm: (json['distanceKm'] as num).toDouble(),
    isOpen: json['isOpen'] ?? true,
    openHours: json['openHours'] ?? '9:00 AM – 9:00 PM',
    mobile: json['mobile'],
    rating: (json['rating'] as num? ?? 4.0).toDouble(),
    totalMedicinesInStock: json['totalMedicinesInStock'] ?? 0,
    homeDelivery: json['homeDelivery'] ?? false,
    availableMedicineIds:
        List<String>.from(json['availableMedicineIds'] ?? []),
  );

  @override
  List<Object?> get props => [id, name, distanceKm];
}

/// Medicine reminder / daily adherence tracking
class MedicineReminder extends Equatable {
  final String id;
  final String medicineId;
  final String medicineName;
  final List<String> times;    // List of times e.g. ["08:00", "14:00", "20:00"]
  final List<String> days;     // Days of week, or ['daily']
  final String dosage;         // e.g. "1 tablet"
  final bool isActive;
  final DateTime startDate;
  final DateTime? endDate;

  const MedicineReminder({
    required this.id,
    required this.medicineId,
    required this.medicineName,
    required this.times,
    required this.days,
    required this.dosage,
    this.isActive = true,
    required this.startDate,
    this.endDate,
  });

  @override
  List<Object?> get props => [id];
}
