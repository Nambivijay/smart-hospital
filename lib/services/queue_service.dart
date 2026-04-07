import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/hospital_models.dart';

class QueueService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream of doctors
  Stream<List<Doctor>> getDoctors() {
    return _db.collection('doctors').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Doctor.fromMap(doc.data())).toList());
  }

  // Request a queue number
  Future<String?> requestQueueNumber(String patientId, String patientName, Doctor doctor) async {
    try {
      // Get the latest queue number for this doctor
      QuerySnapshot latestQueue = await _db
          .collection('queues')
          .where('doctorId', isEqualTo: doctor.uid)
          .orderBy('queueNumber', descending: true)
          .limit(1)
          .get();

      int nextNumber = 1;
      if (latestQueue.docs.isNotEmpty) {
        nextNumber = (latestQueue.docs.first.data() as Map<String, dynamic>)['queueNumber'] + 1;
      }

      DocumentReference docRef = await _db.collection('queues').add({
        'patientId': patientId,
        'patientName': patientName,
        'doctorId': doctor.uid,
        'doctorName': doctor.name,
        'queueNumber': nextNumber,
        'status': QueueStatus.waiting.index,
        'timestamp': FieldValue.serverTimestamp(),
        'isEmergency': false,
      });

      return docRef.id;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  // Stream of current queue for a specific doctor
  Stream<List<QueueEntry>> getDoctorQueue(String doctorId) {
    return _db
        .collection('queues')
        .where('doctorId', isEqualTo: doctorId)
        .where('status', isIn: [QueueStatus.waiting.index, QueueStatus.calling.index])
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => QueueEntry.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // Stream of patient's current queue status
  Stream<QueueEntry?> getPatientQueueStatus(String patientId) {
    return _db
        .collection('queues')
        .where('patientId', isEqualTo: patientId)
        .where('status', isNotEqualTo: QueueStatus.completed.index)
        .orderBy('status')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return QueueEntry.fromMap(
            snapshot.docs.first.data() as Map<String, dynamic>, snapshot.docs.first.id);
      }
      return null;
    });
  }

  // Update queue status (for staff/doctor)
  Future updateQueueStatus(String queueId, QueueStatus status) async {
    return await _db.collection('queues').doc(queueId).update({
      'status': status.index,
    });
  }

  // Get active queue number for a doctor (who is being called right now)
  Stream<int?> getCallingNumber(String doctorId) {
    return _db
        .collection('queues')
        .where('doctorId', isEqualTo: doctorId)
        .where('status', isEqualTo: QueueStatus.calling.index)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return (snapshot.docs.first.data() as Map<String, dynamic>)['queueNumber'];
      }
      return null;
    });
  // Get appointment history for a patient
  Stream<List<QueueEntry>> getAppointmentHistory(String patientId) {
    return _db
        .collection('queues')
        .where('patientId', isEqualTo: patientId)
        .where('status', isEqualTo: QueueStatus.completed.index)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => QueueEntry.fromMap(doc.data() as Map<String, dynamic>, doc.id))
            .toList());
  }

  // Submit feedback for a consultation
  Future submitFeedback(String queueId, String feedback, int rating) async {
    return await _db.collection('queues').doc(queueId).update({
      'feedback': feedback,
      'rating': rating,
    });
  }
}
