import 'package:flutter/material.dart';
import '../models/hostel_model.dart';
import '../repositories/hostel_repository.dart';

class HostelProvider with ChangeNotifier {
  final HostelRepository _repository = HostelRepository();
  
  List<Hostel> _hostels = [];
  List<HostelRoom> _rooms = [];
  List<StudentHostelAssignment> _assignments = [];
  bool _isLoading = false;

  List<Hostel> get hostels => _hostels;
  List<HostelRoom> get rooms => _rooms;
  List<StudentHostelAssignment> get assignments => _assignments;
  bool get isLoading => _isLoading;

  Future<void> fetchHostels() async {
    _isLoading = true;
    notifyListeners();
    _hostels = await _repository.getAllHostels();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addHostel(Hostel hostel) async {
    final id = await _repository.insertHostel(hostel);
    if (id != -1) {
      await fetchHostels();
      return true;
    }
    return false;
  }

  Future<bool> updateHostel(Hostel hostel) async {
    final count = await _repository.updateHostel(hostel);
    if (count > 0) {
      await fetchHostels();
      return true;
    }
    return false;
  }

  Future<bool> deleteHostel(int id) async {
    final count = await _repository.deleteHostel(id);
    if (count > 0) {
      await fetchHostels();
      return true;
    }
    return false;
  }

  Future<void> fetchRooms(int? hostelId) async {
    _isLoading = true;
    notifyListeners();
    if (hostelId != null) {
      _rooms = await _repository.getRoomsByHostel(hostelId);
    } else {
      _rooms = await _repository.getAllRooms();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addRoom(HostelRoom room) async {
    final id = await _repository.insertRoom(room);
    if (id != -1) {
      if (room.hostelId != '') {
         await fetchRooms(int.parse(room.hostelId));
      }
      return true;
    }
    return false;
  }

  Future<void> fetchAssignments() async {
    _isLoading = true;
    notifyListeners();
    _assignments = await _repository.getStudentAssignments();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> assignStudent(StudentHostelAssignment assignment) async {
    final id = await _repository.assignStudentToRoom(assignment);
    if (id != -1) {
      await fetchAssignments();
      return true;
    }
    return false;
  }
}
