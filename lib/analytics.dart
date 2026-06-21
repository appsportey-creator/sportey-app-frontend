import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminAnalyticsPage extends StatefulWidget {
  const AdminAnalyticsPage({super.key});

  @override
  State<AdminAnalyticsPage> createState() => _AdminAnalyticsPageState();
}

class _AdminAnalyticsPageState extends State<AdminAnalyticsPage> {
  // Mock data for pending requests
  List<Map<String, String>> pendingPlayers = [
    {'name': 'John Doe', 'match': 'Friday Smash', 'level': 'Intermediate'},
    {'name': 'Sarah Chen', 'match': 'Morning Rallies', 'level': 'Beginner'},
    {'name': 'Mike Ross', 'match': 'Friday Smash', 'level': 'Advanced'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Stats & Approvals", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // 1. Stats Overview Section
          _buildStatsHeader(),

          const SizedBox(height: 20),

          // 2. Pending Approvals Section Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Pending Approvals", 
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                Chip(
                  label: Text("${pendingPlayers.length}", style: TextStyle(color: Colors.white)),
                  backgroundColor: Colors.redAccent,
                )
              ],
            ),
          ),

          // 3. List of Pending Players
          Expanded(
            child: pendingPlayers.isEmpty 
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: pendingPlayers.length,
                  itemBuilder: (context, index) {
                    final player = pendingPlayers[index];
                    return _buildApprovalCard(player, index);
                  },
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsHeader() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.indigo.shade900,
        borderRadius: BorderRadius.circular(20),
        image: DecorationImage(
          image: NetworkImage("https://www.transparenttextures.com/patterns/cubes.png"),
          opacity: 0.1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _headerStat("Total Players", "154", Icons.people_outline),
              _headerStat("Revenue", "\$4,250", Icons.payments_outlined),
            ],
          ),
          const Divider(color: Colors.white24, height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Monthly Target (80%)", style: TextStyle(color: Colors.white70)),
              const Icon(Icons.trending_up, color: Colors.greenAccent),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: 0.8,
            backgroundColor: Colors.white10,
            color: Colors.greenAccent,
            borderRadius: BorderRadius.circular(10),
          )
        ],
      ),
    );
  }

  Widget _headerStat(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.greenAccent, size: 28),
        const SizedBox(height: 10),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70)),
      ],
    );
  }

  Widget _buildApprovalCard(Map<String, String> player, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text(player['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("Wants to join: ${player['match']}"),
              trailing: Text(player['level']!, style: const TextStyle(color: Colors.blue, fontSize: 12)),
            ),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => setState(() => pendingPlayers.removeAt(index)),
                    child: const Text("Reject", style: TextStyle(color: Colors.red)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    onPressed: () => setState(() => pendingPlayers.removeAt(index)),
                    child: const Text("Approve", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.done_all, size: 50, color: Colors.grey.shade300),
          const SizedBox(height: 10),
          const Text("All caught up! No pending approvals."),
        ],
      ),
    );
  }
}