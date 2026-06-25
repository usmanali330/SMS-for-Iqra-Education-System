import 'dart:convert';

class Hostel {
  final String? id;
  final String name;
  final String type; // Boys, Girls, Co-ed
  final String address;
  final String wardenName;
  final String wardenPhone;
  final int totalRooms;
  final String status; // active, maintenance, inactive
  final DateTime? createdAt;

  Hostel({
    this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.wardenName,
    required this.wardenPhone,
    required this.totalRooms,
    this.status = 'active',
    this.createdAt,
  });

  factory Hostel.fromJson(Map<String, dynamic> json) {
    return Hostel(
      id: json['id']?.toString(),
      name: json['name'] ?? '',
      type: json['type'] ?? 'Boys',
      address: json['address'] ?? '',
      wardenName: json['warden_name'] ?? '',
      wardenPhone: json['warden_phone'] ?? '',
      totalRooms: json['total_rooms'] ?? 0,
      status: json['status'] ?? 'active',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'type': type,
      'address': address,
      'warden_name': wardenName,
      'warden_phone': wardenPhone,
      'total_rooms': totalRooms,
      'status': status,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }
}

class HostelRoom {
  final String? id;
  final String hostelId;
  final String roomNumber;
  final String roomType; // Single, Double, Triple, Dormitory
  final int capacity;
  final int occupiedBeds;
  final double feePerMonth;
  final String status; // available, full, maintenance

  HostelRoom({
    this.id,
    required this.hostelId,
    required this.roomNumber,
    required this.roomType,
    required this.capacity,
    this.occupiedBeds = 0,
    required this.feePerMonth,
    this.status = 'available',
  });

  factory HostelRoom.fromJson(Map<String, dynamic> json) {
    return HostelRoom(
      id: json['id']?.toString(),
      hostelId: json['hostel_id']?.toString() ?? '',
      roomNumber: json['room_number'] ?? '',
      roomType: json['room_type'] ?? 'Double',
      capacity: json['capacity'] ?? 2,
      occupiedBeds: json['occupied_beds'] ?? 0,
      feePerMonth: (json['fee_per_month'] ?? 0.0).toDouble(),
      status: json['status'] ?? 'available',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'hostel_id': hostelId,
      'room_number': roomNumber,
      'room_type': roomType,
      'capacity': capacity,
      'occupied_beds': occupiedBeds,
      'fee_per_month': feePerMonth,
      'status': status,
    };
  }

  int get availableBeds => capacity - occupiedBeds;
}

class StudentHostelAssignment {
  final String? id;
  final int studentId;
  final String? studentName;
  final int roomId;
  final String? roomNumber;
  final String? hostelName;
  final DateTime startDate;
  final DateTime? endDate;
  final String status; // active, left

  StudentHostelAssignment({
    this.id,
    required this.studentId,
    this.studentName,
    required this.roomId,
    this.roomNumber,
    this.hostelName,
    required this.startDate,
    this.endDate,
    this.status = 'active',
  });

  factory StudentHostelAssignment.fromJson(Map<String, dynamic> json) {
    return StudentHostelAssignment(
      id: json['id']?.toString(),
      studentId: json['student_id'] ?? 0,
      studentName: json['student_name'],
      roomId: json['room_id'] ?? 0,
      roomNumber: json['room_number'],
      hostelName: json['hostel_name'],
      startDate: json['start_date'] != null ? DateTime.parse(json['start_date']) : DateTime.now(),
      endDate: json['end_date'] != null ? DateTime.parse(json['end_date']) : null,
      status: json['status'] ?? 'active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'student_id': studentId,
      'room_id': roomId,
      'start_date': startDate.toIso8601String(),
      if (endDate != null) 'end_date': endDate!.toIso8601String(),
      'status': status,
    };
  }
}
