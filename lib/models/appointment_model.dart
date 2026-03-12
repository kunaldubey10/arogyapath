import 'package:equatable/equatable.dart';

/// Appointment status enum
enum AppointmentStatus {
  upcoming,
  inProgress,
  completed,
  cancelled,
  rescheduled,
}

/// Consultation mode
enum ConsultationType {
  video,
  audio,
  chat,
  inPerson,
}

/// Represents a booked doctor appointment
class AppointmentModel extends Equatable {
  final String id;
  final String patientId;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialization;
  final String? doctorImageUrl;
  final DateTime scheduledAt;
  final int durationMinutes;
  final AppointmentStatus status;
  final ConsultationType type;
  final double fee;
  final String? meetingLink;   // Video call link
  final String? prescription;  // Post-consultation prescription
  final String? doctorNotes;
  final String? patientNotes;  // Pre-consultation notes from patient
  final bool isPaid;
  final String bookingRef;     // Short booking reference like AP-20240315-001
  final bool isSynced;         // Whether synced to cloud

  const AppointmentModel({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialization,
    this.doctorImageUrl,
    required this.scheduledAt,
    this.durationMinutes = 15,
    required this.status,
    this.type = ConsultationType.video,
    required this.fee,
    this.meetingLink,
    this.prescription,
    this.doctorNotes,
    this.patientNotes,
    this.isPaid = false,
    required this.bookingRef,
    this.isSynced = false,
  });

  /// Check if the appointment is within the next 24 hours
  bool get isUpcomingSoon {
    final diff = scheduledAt.difference(DateTime.now()).inHours;
    return diff >= 0 && diff <= 24;
  }

  /// Format scheduled time for display
  String get displayDate {
    final now = DateTime.now();
    final diff = scheduledAt.difference(now).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    return '${scheduledAt.day}/${scheduledAt.month}/${scheduledAt.year}';
  }

  String get displayTime {
    final hour = scheduledAt.hour;
    final minute = scheduledAt.minute.toString().padLeft(2, '0');
    final amPm = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $amPm';
  }

  String get statusLabel {
    switch (status) {
      case AppointmentStatus.upcoming:
        return 'Upcoming';
      case AppointmentStatus.inProgress:
        return 'In Progress';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
      case AppointmentStatus.rescheduled:
        return 'Rescheduled';
    }
  }

  String get consultationTypeLabel {
    switch (type) {
      case ConsultationType.video:
        return 'Video Call';
      case ConsultationType.audio:
        return 'Audio Call';
      case ConsultationType.chat:
        return 'Chat';
      case ConsultationType.inPerson:
        return 'In-Person';
    }
  }

  AppointmentModel copyWith({
    AppointmentStatus? status,
    String? prescription,
    String? doctorNotes,
    bool? isPaid,
    bool? isSynced,
    String? meetingLink,
  }) {
    return AppointmentModel(
      id: id,
      patientId: patientId,
      doctorId: doctorId,
      doctorName: doctorName,
      doctorSpecialization: doctorSpecialization,
      doctorImageUrl: doctorImageUrl,
      scheduledAt: scheduledAt,
      durationMinutes: durationMinutes,
      status: status ?? this.status,
      type: type,
      fee: fee,
      meetingLink: meetingLink ?? this.meetingLink,
      prescription: prescription ?? this.prescription,
      doctorNotes: doctorNotes ?? this.doctorNotes,
      patientNotes: patientNotes,
      isPaid: isPaid ?? this.isPaid,
      bookingRef: bookingRef,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'doctorId': doctorId,
    'doctorName': doctorName,
    'doctorSpecialization': doctorSpecialization,
    'doctorImageUrl': doctorImageUrl,
    'scheduledAt': scheduledAt.toIso8601String(),
    'durationMinutes': durationMinutes,
    'status': status.name,
    'type': type.name,
    'fee': fee,
    'meetingLink': meetingLink,
    'prescription': prescription,
    'doctorNotes': doctorNotes,
    'patientNotes': patientNotes,
    'isPaid': isPaid,
    'bookingRef': bookingRef,
    'isSynced': isSynced,
  };

  factory AppointmentModel.fromJson(Map<String, dynamic> json) =>
      AppointmentModel(
        id: json['id'],
        patientId: json['patientId'],
        doctorId: json['doctorId'],
        doctorName: json['doctorName'],
        doctorSpecialization: json['doctorSpecialization'],
        doctorImageUrl: json['doctorImageUrl'],
        scheduledAt: DateTime.parse(json['scheduledAt']),
        durationMinutes: json['durationMinutes'] ?? 15,
        status: AppointmentStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => AppointmentStatus.upcoming,
        ),
        type: ConsultationType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => ConsultationType.video,
        ),
        fee: (json['fee'] as num).toDouble(),
        meetingLink: json['meetingLink'],
        prescription: json['prescription'],
        doctorNotes: json['doctorNotes'],
        patientNotes: json['patientNotes'],
        isPaid: json['isPaid'] ?? false,
        bookingRef: json['bookingRef'],
        isSynced: json['isSynced'] ?? false,
      );

  @override
  List<Object?> get props => [id, status, scheduledAt];
}
