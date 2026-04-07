import 'package:cloud_firestore/cloud_firestore.dart';

class Patient {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String? photoUrl;

  Patient({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    this.photoUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'photoUrl': photoUrl,
    };
  }

  factory Patient.fromMap(Map<String, dynamic> map) {
    return Patient(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      photoUrl: map['photoUrl'],
    );
  }
}

class Doctor {
  final String uid;
  final String name;
  final String email;
  final String department;
  final String specialization;
  final bool isAvailable;
  final String? photoUrl;

  Doctor({
    required this.uid,
    required this.name,
    required this.email,
    required this.department,
    required this.specialization,
    this.isAvailable = true,
    this.photoUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'department': department,
      'specialization': specialization,
      'isAvailable': isAvailable,
      'photoUrl': photoUrl,
    };
  }

  factory Doctor.fromMap(Map<String, dynamic> map) {
    return Doctor(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      department: map['department'] ?? '',
      specialization: map['specialization'] ?? '',
      isAvailable: map['isAvailable'] ?? true,
      photoUrl: map['photoUrl'],
    );
  }
}

enum QueueStatus { waiting, calling, completed, skipped }

class QueueEntry {
  final String id;
  final String patientId;
  final String patientName;
  final String doctorId;
  final String doctorName;
  final int queueNumber;
  final QueueStatus status;
  final DateTime timestamp;
  final bool isEmergency;
  final String? feedback;
  final int? rating;

  QueueEntry({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.doctorName,
    required this.queueNumber,
    required this.status,
    required this.timestamp,
    this.isEmergency = false,
    this.feedback,
    this.rating,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientId': patientId,
      'patientName': patientName,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'queueNumber': queueNumber,
      'status': status.index,
      'timestamp': Timestamp.fromDate(timestamp),
      'isEmergency': isEmergency,
      'feedback': feedback,
      'rating': rating,
    };
  }

  factory QueueEntry.fromMap(Map<String, dynamic> map, String id) {
    return QueueEntry(
      id: id,
      patientId: map['patientId'] ?? '',
      patientName: map['patientName'] ?? '',
      doctorId: map['doctorId'] ?? '',
      doctorName: map['doctorName'] ?? '',
      queueNumber: map['queueNumber'] ?? 0,
      status: QueueStatus.values[map['status'] ?? 0],
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      isEmergency: map['isEmergency'] ?? false,
      feedback: map['feedback'],
      rating: map['rating'],
    );
  }
}
