import 'package:flutter/material.dart';
import 'package:sportey/addons.dart';
import 'package:google_fonts/google_fonts.dart';

class MatchDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> match;

  const MatchDetailsScreen({super.key, required this.match});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              // Hero animation tag must match the Dashboard tag
              background: Hero(
                tag: 'match-image-${match['title']}',
                child: Container(
                  color: Colors.green.shade700,
                  child: const Icon(Icons.sports_tennis, size: 80, color: Colors.white),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(match['title'], style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _badge(match['level'], Colors.orange),
                      const SizedBox(width: 10),
                      _badge("Open", Colors.green),
                    ],
                  ),
                  const Divider(height: 40),
                  _detailRow(Icons.access_time, "Time", match['time']),
                  _detailRow(Icons.people, "Availability", "${match['slots']} slots left"),
                  _detailRow(Icons.location_on, "Location", "Center Court, Downtown"),
                  const SizedBox(height: 30),
                  Text("Notes", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
                  const Text("Please bring your own racket and non-marking shoes."),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green.shade700,
            minimumSize: const Size.fromHeight(55),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => _showAddonsDialog(context),
          child: const Text("JOIN MATCH", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _badge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
    child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
  );

  Widget _detailRow(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Row(
      children: [
        Icon(icon, color: Colors.grey),
        const SizedBox(width: 15),
        Text("$label: ", style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(value),
      ],
    ),
  );

  void _showJoinDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Join"),
        content: const Text("Do you want to secure your slot for this match?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text("Confirm")),
        ],
      ),
    );
  }
    void _showAddonsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Extras"),
        content: const Text("Do you want any addons for this match?"),
        actions: [
          TextButton(onPressed: () => _showJoinDialog(context), child: const Text("No")),
          ElevatedButton(onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => RentalAddonPage(match: match)),
                ), child: const Text("Yes")),
        ],
      ),
    );
  }
}