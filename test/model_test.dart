import 'package:flutter_test/flutter_test.dart';
import 'package:smart_hospital/models/hospital_models.dart';

void main() {
  group('Data Model Tests', () {
    test('Patient model should convert to and from map correctly', () {
      final patient = Patient(
        uid: '123',
        name: 'John Doe',
        phone: '9876543210',
        email: 'john@example.com',
      );

      final map = patient.toMap();
      final fromMap = Patient.fromMap(map);

      expect(fromMap.name, patient.name);
      expect(fromMap.phone, patient.phone);
    });

    test('QueueEntry model should handle status transitions', () {
      final entry = QueueEntry(
        id: 'q1',
        patientId: 'p1',
        patientName: 'John',
        doctorId: 'd1',
        doctorName: 'Dr. Smith',
        queueNumber: 5,
        status: QueueStatus.waiting,
        timestamp: DateTime.now(),
      );

      expect(entry.status, QueueStatus.waiting);
    });
    
    test('Doctor model should handle data mapping', () {
      final doctor = Doctor(
        uid: 'd1',
        name: 'Dr. House',
        email: 'house@ppth.com',
        department: 'Diagnostics',
        specialization: 'Internal Medicine',
        isAvailable: true,
      );

      final map = doctor.toMap();
      final fromMap = Doctor.fromMap(map);

      expect(fromMap.name, doctor.name);
      expect(fromMap.department, doctor.department);
    });
  });
}
