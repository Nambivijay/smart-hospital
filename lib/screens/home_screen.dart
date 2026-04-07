import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:ui';
import '../models/hospital_models.dart';
import '../services/auth_service.dart';
import '../services/queue_service.dart';

class HomeScreen extends StatelessWidget {
  final QueueService _queueService = QueueService();

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<dynamic>(context);

    return Scaffold(
      backgroundColor: Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(user?.name ?? 'Guest'),
              SizedBox(height: 35),
              _buildQueueStatusCard(user?.uid ?? ''),
              SizedBox(height: 40),
              _buildSectionTitle('Specialized Departments'),
              SizedBox(height: 15),
              _buildDepartmentsGrid(),
              SizedBox(height: 40),
              _buildSectionTitle('Verified Doctors'),
              SizedBox(height: 15),
              _buildDoctorList(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildHeader(String name) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back,',
              style: GoogleFonts.outfit(
                fontSize: 16,
                color: Colors.slate[500],
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              name,
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F4C75),
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        Container(
          padding: EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [Color(0xFF3282B8), Color(0xFF0F4C75)]),
          ),
          child: CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white,
            child: Icon(Icons.person_rounded, color: Color(0xFF0F4C75), size: 30),
          ),
        ),
      ],
    ).animate().fade().slideY(begin: -0.2);
  }

  Widget _buildQueueStatusCard(String patientId) {
    return StreamBuilder<QueueEntry?>(
      stream: _queueService.getPatientQueueStatus(patientId),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data == null) {
          return _buildEmptyQueueCard().animate().fadeIn().scale();
        }

        QueueEntry queue = snapshot.data!;
        return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF0F4C75).withOpacity(0.85),
                    Color(0xFF3282B8).withOpacity(0.85),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF0F4C75).withOpacity(0.2),
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.bolt, color: Colors.amber, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'LIVE TRACKING',
                            style: GoogleFonts.outfit(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Text(
                          queue.status.name.toUpperCase(),
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 25),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '#${queue.queueNumber}',
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 52,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -2,
                            ),
                          ),
                          Text(
                            'Position in Queue',
                            style: GoogleFonts.outfit(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            queue.doctorName,
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Consultation Room 304',
                            style: GoogleFonts.outfit(
                              color: Colors.white.withOpacity(0.7),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.95, 0.95));
      },
    );
  }

  Widget _buildEmptyQueueCard() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.slate[200]!),
        boxShadow: [
          BoxShadow(color: Colors.slate[100]!, blurRadius: 15, offset: Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Color(0xFFBBE1FA).withOpacity(0.4),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.calendar_today_rounded, color: Color(0xFF0F4C75)),
          ),
          SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No active sessions',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F4C75),
                  ),
                ),
                Text(
                  'Explore doctors and start a queue',
                  style: GoogleFonts.outfit(color: Colors.slate[500], fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F4C75),
            letterSpacing: -0.5,
          ),
        ),
        Text(
          'See all',
          style: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF3282B8),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildDepartmentsGrid() {
    final depts = [
      {'name': 'Cardiology', 'icon': Icons.favorite_rounded, 'color': Color(0xFFFFF1F1)},
      {'name': 'Dental', 'icon': Icons.medical_services_rounded, 'color': Color(0xFFF0F7FF)},
      {'name': 'Neurology', 'icon': Icons.psychology_rounded, 'color': Color(0xFFF8F0FF)},
      {'name': 'Eye Care', 'icon': Icons.visibility_rounded, 'color': Color(0xFFF0FFF4)},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 2.2,
      ),
      itemCount: depts.length,
      itemBuilder: (context, index) {
        return Container(
          decoration: BoxDecoration(
            color: depts[index]['color'] as Color,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: (depts[index]['color'] as Color).withOpacity(0.5)),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {},
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Icon(depts[index]['icon'] as IconData, size: 24, color: Color(0xFF0F4C75)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        depts[index]['name'] as String,
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F4C75),
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ).animate().fadeIn(delay: (500 + index * 100).ms).slideX(begin: 0.1);
      },
    );
  }

  Widget _buildDoctorList() {
    return StreamBuilder<List<Doctor>>(
      stream: _queueService.getDoctors(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return _buildNoDoctorsFound();

        return ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            Doctor doc = snapshot.data![index];
            return Container(
              margin: EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.slate[100]!, blurRadius: 15, offset: Offset(0, 8)),
                ],
              ),
              child: ListTile(
                contentPadding: EdgeInsets.all(16),
                leading: Hero(
                  tag: doc.uid,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Color(0xFFBBE1FA).withOpacity(0.5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        doc.name[0],
                        style: GoogleFonts.outfit(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F4C75),
                        ),
                      ),
                    ),
                  ),
                ),
                title: Text(
                  doc.name,
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color(0xFF0F4C75),
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    '${doc.specialization} • ${doc.department}',
                    style: GoogleFonts.outfit(color: Colors.slate[500], fontSize: 13),
                  ),
                ),
                trailing: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Color(0xFF0F4C75),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Join',
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
                onTap: () {},
              ),
            ).animate().fadeIn(delay: (700 + index * 100).ms).slideY(begin: 0.2);
          },
        );
      },
    );
  }

  Widget _buildNoDoctorsFound() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20.0),
        child: Text(
          'No doctors available at the moment.',
          style: GoogleFonts.outfit(color: Colors.slate[400]),
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      height: 90,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
      ),
      child: BottomNavigationBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Color(0xFF0F4C75),
        unselectedItemColor: Colors.slate[300],
        selectedLabelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 12),
        unselectedLabelStyle: GoogleFonts.outfit(fontSize: 12),
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) Navigator.pushNamed(context, '/history');
        },
        items: [
          BottomNavigationBarItem(
            icon: Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: Icon(Icons.home_rounded),
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: Icon(Icons.history_rounded),
            ),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: Icon(Icons.notifications_rounded),
            ),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: Icon(Icons.person_rounded),
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
