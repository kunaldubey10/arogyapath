import 'package:equatable/equatable.dart';

/// Types of health records
enum HealthRecordType {
  prescription,
  labReport,
  vaccination,
  doctorNote,
  medicalHistory,
  xRay,
  scan,
  other,
}

/// Health record sync status
enum SyncStatus {
  synced,
  pending,
  failed,
}

/// A single health record entry
class HealthRecord extends Equatable {
  final String id;
  final String patientId;
  final HealthRecordType type;
  final String title;
  final String? description;
  final DateTime recordDate;
  final DateTime createdAt;
  final String? doctorName;
  final String? hospitalName;
  final List<String> filePaths;      // Local file paths (encrypted)
  final List<String> fileUrls;       // Cloud URLs (when synced)
  final Map<String, dynamic>? metadata; // Type-specific data
  final SyncStatus syncStatus;
  final bool isEncrypted;
  final List<String> tags;

  const HealthRecord({
    required this.id,
    required this.patientId,
    required this.type,
    required this.title,
    this.description,
    required this.recordDate,
    required this.createdAt,
    this.doctorName,
    this.hospitalName,
    this.filePaths = const [],
    this.fileUrls = const [],
    this.metadata,
    this.syncStatus = SyncStatus.pending,
    this.isEncrypted = true,
    this.tags = const [],
  });

  String get typeLabel {
    switch (type) {
      case HealthRecordType.prescription:
        return 'Prescription';
      case HealthRecordType.labReport:
        return 'Lab Report';
      case HealthRecordType.vaccination:
        return 'Vaccination';
      case HealthRecordType.doctorNote:
        return 'Doctor Note';
      case HealthRecordType.medicalHistory:
        return 'Medical History';
      case HealthRecordType.xRay:
        return 'X-Ray';
      case HealthRecordType.scan:
        return 'Scan/MRI';
      case HealthRecordType.other:
        return 'Other';
    }
  }

  String get displayDate {
    return '${recordDate.day.toString().padLeft(2, '0')}/'
        '${recordDate.month.toString().padLeft(2, '0')}/'
        '${recordDate.year}';
  }

  HealthRecord copyWith({
    String? title,
    String? description,
    List<String>? fileUrls,
    SyncStatus? syncStatus,
    Map<String, dynamic>? metadata,
  }) {
    return HealthRecord(
      id: id,
      patientId: patientId,
      type: type,
      title: title ?? this.title,
      description: description ?? this.description,
      recordDate: recordDate,
      createdAt: createdAt,
      doctorName: doctorName,
      hospitalName: hospitalName,
      filePaths: filePaths,
      fileUrls: fileUrls ?? this.fileUrls,
      metadata: metadata ?? this.metadata,
      syncStatus: syncStatus ?? this.syncStatus,
      isEncrypted: isEncrypted,
      tags: tags,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'type': type.name,
    'title': title,
    'description': description,
    'recordDate': recordDate.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'doctorName': doctorName,
    'hospitalName': hospitalName,
    'filePaths': filePaths,
    'fileUrls': fileUrls,
    'metadata': metadata,
    'syncStatus': syncStatus.name,
    'isEncrypted': isEncrypted,
    'tags': tags,
  };

  factory HealthRecord.fromJson(Map<String, dynamic> json) => HealthRecord(
    id: json['id'],
    patientId: json['patientId'],
    type: HealthRecordType.values.firstWhere(
      (e) => e.name == json['type'],
      orElse: () => HealthRecordType.other,
    ),
    title: json['title'],
    description: json['description'],
    recordDate: DateTime.parse(json['recordDate']),
    createdAt: DateTime.parse(json['createdAt']),
    doctorName: json['doctorName'],
    hospitalName: json['hospitalName'],
    filePaths: List<String>.from(json['filePaths'] ?? []),
    fileUrls: List<String>.from(json['fileUrls'] ?? []),
    metadata: json['metadata'],
    syncStatus: SyncStatus.values.firstWhere(
      (e) => e.name == json['syncStatus'],
      orElse: () => SyncStatus.pending,
    ),
    isEncrypted: json['isEncrypted'] ?? true,
    tags: List<String>.from(json['tags'] ?? []),
  );

  @override
  List<Object?> get props => [id, type, recordDate];
}
