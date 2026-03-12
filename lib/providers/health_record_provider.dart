import 'package:flutter/foundation.dart';
import '../models/health_record_model.dart';
import '../data/mock/mock_health_records.dart';

/// Manages health records: offline storage, sync, CRUD operations
class HealthRecordProvider extends ChangeNotifier {
  List<HealthRecord> _records = [];
  HealthRecordType? _filterType;
  bool _isLoading = false;
  bool _isSyncing = false;
  String? _error;
  int _pendingSyncCount = 0;

  List<HealthRecord> get records {
    if (_filterType == null) return _sortedRecords;
    return _sortedRecords
        .where((r) => r.type == _filterType)
        .toList();
  }

  List<HealthRecord> get _sortedRecords =>
      List.from(_records)
        ..sort((a, b) => b.recordDate.compareTo(a.recordDate));

  HealthRecordType? get filterType => _filterType;
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  String? get error => _error;
  int get pendingSyncCount => _pendingSyncCount;
  bool get hasPendingSync => _pendingSyncCount > 0;

  /// Load records from local storage (offline-first pattern)
  Future<void> loadRecords(String patientId) async {
    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 400));
      // In production: read from Hive/SQLite encrypted local DB
      _records = kMockHealthRecords;
      _updatePendingCount();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load records.';
    } finally {
      _setLoading(false);
    }
  }

  /// Add a new health record (saved locally first, synced when online)
  Future<void> addRecord(HealthRecord record) async {
    _records.add(record);
    _updatePendingCount();
    notifyListeners();
    // In production: save to Hive/SQLite, then attempt sync
  }

  /// Update an existing record
  Future<void> updateRecord(HealthRecord updated) async {
    final idx = _records.indexWhere((r) => r.id == updated.id);
    if (idx != -1) {
      _records[idx] = updated;
      _updatePendingCount();
      notifyListeners();
    }
  }

  /// Delete a record
  Future<void> deleteRecord(String recordId) async {
    _records.removeWhere((r) => r.id == recordId);
    _updatePendingCount();
    notifyListeners();
  }

  /// Sync pending records to cloud when internet is available
  Future<void> syncToCloud() async {
    if (_isSyncing) return;
    _isSyncing = true;
    notifyListeners();

    try {
      await Future.delayed(const Duration(seconds: 2)); // Simulate upload
      // Mark all pending records as synced
      _records = _records.map((r) {
        if (r.syncStatus == SyncStatus.pending) {
          return r.copyWith(syncStatus: SyncStatus.synced);
        }
        return r;
      }).toList();
      _pendingSyncCount = 0;
    } catch (e) {
      // Mark failed records
      _records = _records.map((r) {
        if (r.syncStatus == SyncStatus.pending) {
          return r.copyWith(syncStatus: SyncStatus.failed);
        }
        return r;
      }).toList();
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  /// Set a filter for record type
  void setFilter(HealthRecordType? type) {
    _filterType = type;
    notifyListeners();
  }

  /// Get QR code data for patient ID card
  String getPatientQrData(String patientId, String patientName) {
    return 'AROGYAPATH:PATIENT:$patientId:${patientName.replaceAll(' ', '_')}';
  }

  void _updatePendingCount() {
    _pendingSyncCount =
        _records.where((r) => r.syncStatus == SyncStatus.pending).length;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
