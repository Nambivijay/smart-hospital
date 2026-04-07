import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/hospital_models.dart';
import '../services/queue_service.dart';

class DoctorDashboardScreen extends StatelessWidget {
  final String doctorId;
  final String doctorName;
  final QueueService _queueService = QueueService();

  DoctorDashboardScreen({required this.doctorId, required this.doctorName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF4F7FA),
      appBar: AppBar(
        title: Text('Doctor Dashboard', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Color(0xFF0F4C75),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDocProfile(),
            SizedBox(height: 30),
            _buildCallingSection(),
            SizedBox(height: 30),
            Text(
              'Waiting Patients',
              style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F4C75)),
            ),
            SizedBox(height: 15),
            Expanded(child: _buildQueueList()),
          ],
        ),
      ),
    );
  }

  Widget _buildDocProfile() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Color(0xFFBBE1FA),
            child: Icon(Icons.person, size: 30, color: Color(0xFF0F4C75)),
          ),
          SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(doctorName, style: GoogleFonts.outfit(fontSize: 20, fontWeight: FontWeight.bold)),
              Text('Available for Consultations', style: GoogleFonts.outfit(color: Colors.green, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCallingSection() {
    return StreamBuilder<int?>(
      stream: _queueService.getCallingNumber(doctorId),
      builder: (context, snapshot) {
        bool isCalling = snapshot.hasData && snapshot.data != null;
        return Container(
          padding: EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: isCalling ? Color(0xFF0F4C75) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: isCalling ? null : Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            children: [
              Text(
                isCalling ? 'CURRENTLY CALLING' : 'READY FOR NEXT PATIENT',
                style: GoogleFonts.outfit(
                  color: isCalling ? Colors.white70 : Colors.grey,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              SizedBox(height: 10),
              Text(
                isCalling ? '#${snapshot.data}' : '---',
                style: GoogleFonts.outfit(
                  color: isCalling ? Colors.white : Color(0xFF0F4C75),
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isCalling ? Colors.green : Color(0xFF3282B8),
                      padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                      shape: RoundedRectangleHandle(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () {
                      // Logic to call next or complete current
                    },
                    child: Text(
                      isCalling ? 'Complete' : 'Call Next',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                  if (isCalling) ...[
                    SizedBox(width: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.white38),
                        padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                        shape: RoundedRectangleHandle(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {},
                      child: Text('Skip', style: GoogleFonts.outfit(color: Colors.white)),
                    ),
                  ],
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQueueList() {
    return StreamBuilder<List<QueueEntry>>(
      stream: _queueService.getDoctorQueue(doctorId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
        if (snapshot.data!.isEmpty) return Center(child: Text('No patients waiting'));

        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            QueueEntry entry = snapshot.data![index];
            bool isCalling = entry.status == QueueStatus.calling;
            
            return Container(
              margin: EdgeInsets.only(bottom: 12),
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: isCalling ? Color(0xFFBBE1FA).withOpacity(0.3) : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: isCalling ? Border.all(color: Color(0xFF3282B8)) : null,
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: entry.isEmergency ? Colors.red[100] : Color(0xFFF4F7FA),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        '${entry.queueNumber}',
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold,
                          color: entry.isEmergency ? Colors.red : Color(0xFF0F4C75),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.patientName, style: GoogleFonts.outfit(fontWeight: FontWeight.w600)),
                        if (entry.isEmergency)
                          Text('EMERGENCY', style: GoogleFonts.outfit(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  if (entry.status == QueueStatus.waiting)
                    IconButton(
                      icon: Icon(Icons.campaign_outlined, color: Color(0xFF3282B8)),
                      onPressed: () {
                        _queueService.updateQueueStatus(entry.id, QueueStatus.calling);
                      },
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
