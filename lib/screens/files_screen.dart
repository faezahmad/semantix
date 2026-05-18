import 'package:flutter/material.dart';

class FilesScreen extends StatelessWidget {
  const FilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> items = [
      {'name': 'Java2_midterm.pdf', 'date': '2024-12-30', 'score': '92%', 'color': const Color(0xFF6366F1)},
      {'name': 'DataStructures_Final.pdf', 'date': '2024-12-29', 'score': '87%', 'color': const Color(0xFFF59E0B)},
      {'name': 'Algorithm_Assignment3.docx', 'date': '2024-12-28', 'score': '78%', 'color': const Color(0xFF10B981)},
      {'name': 'Essay_Literature.pdf', 'date': '2024-12-27', 'score': '95%', 'color': const Color(0xFFEF4444)},
      {'name': 'Research_Paper_AI.pdf', 'date': '2024-12-26', 'score': '95%', 'color': const Color(0xFF6366F1)},
      {'name': 'WebDev_Project.zip', 'date': '2024-12-25', 'score': '71%', 'color': const Color(0xFFEC4899)},
      {'name': 'Database_Homework2.pdf', 'date': '2024-12-24', 'score': '89%', 'color': const Color(0xFFF59E0B)},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Detection History',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Review your plagiarism reports',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 140),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return _buildHistoryItem(
                item['name'],
                item['date'],
                item['score'],
                item['color'],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryItem(String name, String time, String score, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.description_rounded, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  time,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Text(
              score,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
