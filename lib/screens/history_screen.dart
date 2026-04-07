import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../models/hospital_models.dart';
import '../services/queue_service.dart';

class HistoryScreen extends StatelessWidget {
  final QueueService _queueService = QueueService();

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<dynamic>(context);

    return Scaffold(
      backgroundColor: Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Consultation History',
          style: GoogleFonts.outfit(
            color: Color(0xFF0F4C75),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: IconThemeData(color: Color(0xFF0F4C75)),
      ),
      body: StreamBuilder<List<QueueEntry>>(
        stream: Stream.fromFuture(_queueService.getAppointmentHistory(user?.uid ?? '')),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Color(0xFF0F4C75)));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: EdgeInsets.all(24.0),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              QueueEntry entry = snapshot.data![index];
              return _buildHistoryItem(context, entry, index);
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: Color(0xFFBBE1FA).withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.history_rounded, size: 80, color: Color(0xFF0F4C75)),
          ),
          SizedBox(height: 25),
          Text(
            'No history found',
            style: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F4C75),
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Your completed appointments will appear here.',
            style: GoogleFonts.outfit(color: Colors.slate[500]),
          ),
        ],
      ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.8, 0.8)),
    );
  }

  Widget _buildHistoryItem(BuildContext context, QueueEntry entry, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.slate[100]!,
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _showFeedbackDialog(context, entry),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat('MMM dd, yyyy • hh:mm a').format(entry.timestamp),
                      style: GoogleFonts.outfit(
                        color: Color(0xFF3282B8),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Completed',
                        style: GoogleFonts.outfit(
                          color: Colors.green[700],
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 15),
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Color(0xFFBBE1FA).withOpacity(0.4),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.person_rounded, color: Color(0xFF0F4C75)),
                    ),
                    SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.doctorName,
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Color(0xFF0F4C75),
                            ),
                          ),
                          Text(
                            'General Consultation',
                            style: GoogleFonts.outfit(color: Colors.slate[500], fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (entry.rating != null) ...[
                  SizedBox(height: 15),
                  Divider(color: Colors.slate[100]),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                      SizedBox(width: 6),
                      Text(
                        '${entry.rating}.0',
                        style: GoogleFonts.outfit(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F4C75),
                        ),
                      ),
                      SizedBox(width: 15),
                      Expanded(
                        child: Text(
                          entry.feedback ?? '',
                          style: GoogleFonts.outfit(
                            color: Colors.slate[600],
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.1);
  }

  void _showFeedbackDialog(BuildContext context, QueueEntry entry) {
    int selectedRating = entry.rating ?? 5;
    String feedback = entry.feedback ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Container(
          padding: EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Care Experience',
                style: GoogleFonts.outfit(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F4C75),
                ),
              ),
              Text(
                'How was your visit with ${entry.doctorName}?',
                style: GoogleFonts.outfit(color: Colors.slate[500]),
              ),
              SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    iconSize: 40,
                    icon: Icon(
                      index < selectedRating ? Icons.star_rounded : Icons.star_outline_rounded,
                      color: index < selectedRating ? Colors.amber : Colors.slate[300],
                    ),
                    onPressed: () => setState(() => selectedRating = index + 1),
                  );
                }),
              ),
              SizedBox(height: 25),
              TextField(
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Tell us more about your experience...',
                  hintStyle: GoogleFonts.outfit(color: Colors.slate[400]),
                  filled: true,
                  fillColor: Colors.slate[50],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (val) => feedback = val,
              ),
              SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF0F4C75),
                    shape: RoundedRectangleHandle(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: Text(
                    'Submit Feedback',
                    style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  onPressed: () async {
                    await _queueService.submitFeedback(entry.id, feedback, selectedRating);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Thank you for your feedback!'),
                        backgroundColor: Color(0xFF0F4C75),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleHandle(borderRadius: BorderRadius.circular(10)),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
