import 'package:flutter/foundation.dart';
import '../models/appointment_model.dart';
import '../models/doctor_model.dart';
import '../data/mock/mock_doctors.dart';

/// Manages consultation: doctor search, filtering, appointment booking
class ConsultationProvider extends ChangeNotifier {
  List<DoctorModel> _allDoctors = List.from(kMockDoctors);
  List<DoctorModel> _filteredDoctors = List.from(kMockDoctors);
  List<AppointmentModel> _appointments = [];
  DoctorModel? _selectedDoctor;
  String _searchQuery = '';
  String _selectedSpecialization = 'All';
  bool _showOnlyAvailable = false;
  bool _isLoading = false;
  String? _error;
  AppointmentModel? _lastBookedAppointment;

  // Getters
  List<DoctorModel> get doctors => _filteredDoctors;
  List<AppointmentModel> get appointments => _appointments;
  List<AppointmentModel> get upcomingAppointments => _appointments
      .where((a) =>
          a.status == AppointmentStatus.upcoming ||
          a.status == AppointmentStatus.inProgress)
      .toList()
    ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  DoctorModel? get selectedDoctor => _selectedDoctor;
  String get selectedSpecialization => _selectedSpecialization;
  bool get showOnlyAvailable => _showOnlyAvailable;
  bool get isLoading => _isLoading;
  String? get error => _error;
  AppointmentModel? get lastBookedAppointment => _lastBookedAppointment;

  /// Load doctors from backend or cache
  Future<void> loadDoctors() async {
    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 800)); // Simulate API
      _allDoctors = List.from(kMockDoctors);
      _applyFilters();
    } catch (e) {
      _error = 'Failed to load doctors. Showing cached data.';
      _filteredDoctors = List.from(kMockDoctors);
    } finally {
      _setLoading(false);
    }
  }

  /// Load mock appointments for current user
  Future<void> loadAppointments(String patientId) async {
    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      _appointments = _generateMockAppointments(patientId);
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load appointments.';
    } finally {
      _setLoading(false);
    }
  }

  /// Book a new appointment
  Future<bool> bookAppointment({
    required DoctorModel doctor,
    required DateTime scheduledAt,
    required ConsultationType type,
    String? patientNotes,
    required String patientId,
  }) async {
    _setLoading(true);
    try {
      await Future.delayed(const Duration(seconds: 1));

      final appointment = AppointmentModel(
        id: 'apt-${DateTime.now().millisecondsSinceEpoch}',
        patientId: patientId,
        doctorId: doctor.id,
        doctorName: doctor.name,
        doctorSpecialization: doctor.specialization,
        doctorImageUrl: doctor.profileImageUrl,
        scheduledAt: scheduledAt,
        durationMinutes: 15,
        status: AppointmentStatus.upcoming,
        type: type,
        fee: doctor.consultationFee,
        patientNotes: patientNotes,
        bookingRef: _generateBookingRef(),
        isSynced: false,
      );

      _appointments.insert(0, appointment);
      _lastBookedAppointment = appointment;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Booking failed. Please try again.';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Cancel an appointment
  Future<void> cancelAppointment(String appointmentId) async {
    final idx = _appointments.indexWhere((a) => a.id == appointmentId);
    if (idx != -1) {
      _appointments[idx] = _appointments[idx].copyWith(
        status: AppointmentStatus.cancelled,
      );
      notifyListeners();
    }
  }

  /// Apply search and filters
  void searchDoctors(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void filterBySpecialization(String specialization) {
    _selectedSpecialization = specialization;
    _applyFilters();
  }

  void toggleAvailableFilter() {
    _showOnlyAvailable = !_showOnlyAvailable;
    _applyFilters();
  }

  void selectDoctor(DoctorModel doctor) {
    _selectedDoctor = doctor;
    notifyListeners();
  }

  void clearSelectedDoctor() {
    _selectedDoctor = null;
    notifyListeners();
  }

  // ── PRIVATE ───────────────────────────────────────────────────

  void _applyFilters() {
    List<DoctorModel> result = List.from(_allDoctors);

    // Search filter
    if (_searchQuery.isNotEmpty) {
      result = result.where((d) {
        final q = _searchQuery.toLowerCase();
        return d.name.toLowerCase().contains(q) ||
            d.specialization.toLowerCase().contains(q) ||
            d.location!.toLowerCase().contains(q);
      }).toList();
    }

    // Specialization filter
    if (_selectedSpecialization != 'All') {
      result = result.where((d) {
        return d.specialization
            .toLowerCase()
            .contains(_selectedSpecialization.toLowerCase());
      }).toList();
    }

    // Availability filter
    if (_showOnlyAvailable) {
      result = result.where((d) => d.isAvailableNow).toList();
    }

    _filteredDoctors = result;
    notifyListeners();
  }

  String _generateBookingRef() {
    final now = DateTime.now();
    return 'AP-${now.year}${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}-'
        '${(now.millisecondsSinceEpoch % 10000).toString().padLeft(4, '0')}';
  }

  List<AppointmentModel> _generateMockAppointments(String patientId) {
    final now = DateTime.now();
    return [
      AppointmentModel(
        id: 'apt-mock-1',
        patientId: patientId,
        doctorId: 'd1',
        doctorName: 'Dr. Priya Sharma',
        doctorSpecialization: 'General Physician',
        scheduledAt: now.add(const Duration(hours: 3)),
        status: AppointmentStatus.upcoming,
        type: ConsultationType.video,
        fee: 150,
        bookingRef: 'AP-20260311-0042',
        isSynced: true,
      ),
      AppointmentModel(
        id: 'apt-mock-2',
        patientId: patientId,
        doctorId: 'd3',
        doctorName: 'Dr. Lakshmi Reddy',
        doctorSpecialization: 'Gynaecologist',
        scheduledAt: now.add(const Duration(days: 2)),
        status: AppointmentStatus.upcoming,
        type: ConsultationType.video,
        fee: 300,
        bookingRef: 'AP-20260313-0018',
        isSynced: true,
      ),
      AppointmentModel(
        id: 'apt-mock-3',
        patientId: patientId,
        doctorId: 'd6',
        doctorName: 'Dr. Suresh Nair',
        doctorSpecialization: 'Cardiologist',
        scheduledAt: now.subtract(const Duration(days: 7)),
        status: AppointmentStatus.completed,
        type: ConsultationType.video,
        fee: 500,
        prescription: 'Amlodipine 5mg OD. Lifestyle changes advised.',
        doctorNotes: 'BP well controlled. Continue current medication.',
        bookingRef: 'AP-20260304-0091',
        isSynced: true,
      ),
    ];
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
