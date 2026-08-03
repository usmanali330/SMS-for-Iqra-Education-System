import 'package:flutter/material.dart';
import '../models/models.dart';
import '../repositories/transport_repository.dart';

class TransportProvider with ChangeNotifier {
  final TransportRepository _repository = TransportRepository();

  List<TransportVehicle> _vehicles = [];
  List<StudentTransport> _assignments = [];
  List<VehicleMaintenance> _maintenanceLogs = [];
  bool _isLoading = false;

  List<TransportVehicle> get vehicles => _vehicles;
  List<StudentTransport> get assignments => _assignments;
  List<VehicleMaintenance> get maintenanceLogs => _maintenanceLogs;
  bool get isLoading => _isLoading;

  Future<void> fetchVehicles({String? search, String? status}) async {
    _isLoading = true;
    notifyListeners();
    _vehicles = await _repository.getAllVehicles(
      search: search,
      status: status,
    );
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addVehicle(TransportVehicle vehicle) async {
    final id = await _repository.insertVehicle(vehicle);
    if (id != 0) {
      await fetchVehicles();
      return true;
    }
    return false;
  }

  Future<bool> updateVehicle(TransportVehicle vehicle) async {
    final count = await _repository.updateVehicle(vehicle);
    if (count > 0) {
      await fetchVehicles();
      return true;
    }
    return false;
  }

  Future<bool> deleteVehicle(String id) async {
    final count = await _repository.deleteVehicle(id);
    if (count > 0) {
      await fetchVehicles();
      return true;
    }
    return false;
  }

  Future<void> loadVehicles() async {
    await fetchVehicles();
  }

  Future<void> loadAssignments() async {
    await fetchAssignments();
  }

  Future<bool> assignStudent({
    required int studentId,
    required int vehicleId,
    required DateTime startDate,
  }) async {
    await _repository.removeStudentFromTransport(studentId);
    final id = await _repository.assignStudentToVehicle(
      studentId,
      vehicleId,
      startDate: startDate,
    );
    if (id != 0) {
      await fetchAssignments();
      return true;
    }
    return false;
  }

  Future<void> removeStudent(int studentId) async {
    await _repository.removeStudentFromTransport(studentId);
    await fetchAssignments();
  }

  Future<void> fetchAssignments({
    int? vehicleId,
    int? studentId,
    String? status,
  }) async {
    _isLoading = true;
    notifyListeners();
    _assignments = await _repository.getStudentAssignments(
      vehicleId: vehicleId,
      studentId: studentId,
      status: status,
    );
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchMaintenanceLogs(int vehicleId) async {
    _isLoading = true;
    notifyListeners();
    _maintenanceLogs = await _repository.getMaintenanceLogs(vehicleId);
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addMaintenance(VehicleMaintenance maintenance) async {
    final id = await _repository.insertMaintenance(maintenance);
    if (id != 0) {
      await fetchMaintenanceLogs(maintenance.vehicleId);
      return true;
    }
    return false;
  }

  Future<bool> deleteMaintenance(String id, int vehicleId) async {
    final count = await _repository.deleteMaintenance(id);
    if (count > 0) {
      await fetchMaintenanceLogs(vehicleId);
      return true;
    }
    return false;
  }

  void clear() {
    _vehicles = [];
    _assignments = [];
    _maintenanceLogs = [];
    _isLoading = false;
    notifyListeners();
  }
}
