import 'package:flutter/material.dart';
import 'package:sportey/matchDetails.dart';
import 'package:google_fonts/google_fonts.dart';

class ListPlayertmatches extends StatelessWidget {
  // Mock data - in a real app, this would come from a database
  final List<Map<String, dynamic>> availableMatches = [
    {'title': 'Friday Night Smashes', 'level': 'Intermediate', 'slots': '2', 'time': '7:00 PM'},
    {'title': 'Morning Rallies', 'level': 'Beginner', 'slots': '4', 'time': '9:00 AM'},
    {'title': 'Pro Singles Training', 'level': 'Advanced', 'slots': '1', 'time': '6:00 PM'},
  ];

  ListPlayertmatches({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text("Discover Matches", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: availableMatches.length,
        itemBuilder: (context, index) {
          final match = availableMatches[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: InkWell(
              onTap: () {
                // NAVIGATION HAPPENS HERE
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => MatchDetailsScreen(match: match)),
                );
              },
              borderRadius: BorderRadius.circular(15),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    // Hero tag matches the detail page for the animation
                    Hero(
                      tag: 'match-image-${match['title']}',
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.sports_tennis, color: Colors.green),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(match['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 5),
                          Text("${match['time']} • ${match['level']}", style: TextStyle(color: Colors.grey.shade600)),
                          const SizedBox(height: 5),
                          Text("${match['slots']} slots left", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}