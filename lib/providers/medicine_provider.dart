import 'package:flutter/foundation.dart';
import '../models/medicine_model.dart';
import '../data/mock/mock_medicines.dart';

/// Manages medicine search, pharmacy discovery, and reminders
class MedicineProvider extends ChangeNotifier {
  List<MedicineModel> _allMedicines = List.from(kMockMedicines);
  List<MedicineModel> _searchResults = [];
  List<PharmacyModel> _pharmacies = List.from(kMockPharmacies);
  List<MedicineReminder> _reminders = [];
  MedicineModel? _selectedMedicine;
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isSearching = false;
  String? _error;

  List<MedicineModel> get searchResults =>
      _isSearching ? _searchResults : _allMedicines;

  /// Alias for screens that use 'medicines' directly
  List<MedicineModel> get medicines => searchResults;
  List<PharmacyModel> get pharmacies => _pharmacies;
  List<MedicineReminder> get reminders => _reminders;
  MedicineModel? get selectedMedicine => _selectedMedicine;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get error => _error;

  /// Load initial data
  Future<void> initialize() async {
    _setLoading(true);
    await Future.delayed(const Duration(milliseconds: 600));
    _allMedicines = List.from(kMockMedicines);
    _pharmacies = List.from(kMockPharmacies);
    _setLoading(false);
  }

  /// Search medicines by name or generic name
  void searchMedicines(String query) {
    _searchQuery = query;
    if (query.trim().isEmpty) {
      _isSearching = false;
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isSearching = true;
    final q = query.toLowerCase();
    _searchResults = _allMedicines.where((m) {
      return m.name.toLowerCase().contains(q) ||
          m.genericName.toLowerCase().contains(q) ||
          m.category.toLowerCase().contains(q) ||
          m.usedFor.any((u) => u.toLowerCase().contains(q));
    }).toList();
    notifyListeners();
  }

  /// Filter medicines by category
  void filterByCategory(String category) {
    if (category.isEmpty) {
      _isSearching = false;
      _searchResults = [];
    } else {
      _isSearching = true;
      _searchResults = _allMedicines
          .where((m) => m.category.toLowerCase().contains(category.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  /// Clear search
  void clearSearch() {
    _searchQuery = '';
    _isSearching = false;
    _searchResults = [];
    notifyListeners();
  }

  /// Select a medicine for detail view
  void selectMedicine(MedicineModel medicine) {
    _selectedMedicine = medicine;
    notifyListeners();
  }

  /// Get pharmacies that have a specific medicine
  List<PharmacyModel> getPharmaciesForMedicine(String medicineId) {
    return _pharmacies
        .where((p) => p.availableMedicineIds.contains(medicineId))
        .toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
  }

  /// Add a medicine reminder
  void addReminder(MedicineReminder reminder) {
    _reminders.add(reminder);
    notifyListeners();
  }

  /// Toggle reminder active state
  void toggleReminder(String reminderId) {
    final idx = _reminders.indexWhere((r) => r.id == reminderId);
    if (idx != -1) {
      final r = _reminders[idx];
      _reminders[idx] = MedicineReminder(
        id: r.id,
        medicineId: r.medicineId,
        medicineName: r.medicineName,
        times: r.times,
        days: r.days,
        dosage: r.dosage,
        isActive: !r.isActive,
        startDate: r.startDate,
        endDate: r.endDate,
      );
      notifyListeners();
    }
  }

  /// Remove a reminder
  void removeReminder(String reminderId) {
    _reminders.removeWhere((r) => r.id == reminderId);
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
