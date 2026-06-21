import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminMatchList extends StatelessWidget {
  // Expanded Mock Data
  final List<Map<String, dynamic>> matches = [
    {'title': 'Friday Night Smash', 'time': '7:00 PM', 'status': 'Active', 'players': '8/10'},
    {'title': 'Weekend Warrior Cup', 'time': 'Sat, 10:00 AM', 'status': 'Upcoming', 'players': '2/12'},
    {'title': 'Morning Rallies', 'time': 'Sun, 8:00 AM', 'status': 'Upcoming', 'players': '0/4'},
    {'title': 'New Year Open', 'time': 'Jan 1, 2026', 'status': 'History', 'players': '20/20'},
    {'title': 'Monday Training', 'time': 'Feb 2, 2026', 'status': 'History', 'players': '4/4'},
  ];

  AdminMatchList({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, // Updated to 3
      child: Scaffold(
        appBar: AppBar(
          title: Text("Match Records", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
          bottom: const TabBar(
            indicatorColor: Colors.orange,
            labelColor: Colors.orange,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(icon: Icon(Icons.flash_on), text: "Active"),
              Tab(icon: Icon(Icons.upcoming), text: "Upcoming"),
              Tab(icon: Icon(Icons.history), text: "History"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildMatchList('Active', Colors.green),
            _buildMatchList('Upcoming', Colors.blue),
            _buildMatchList('History', Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchList(String statusFilter, Color themeColor) {
    final filteredList = matches.where((m) => m['status'] == statusFilter).toList();

    if (filteredList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open, size: 64, color: Colors.grey.shade300),
            Text("No $statusFilter matches found.", style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(15),
      itemCount: filteredList.length,
      itemBuilder: (context, index) {
        final match = filteredList[index];
        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(15)
          ),
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: themeColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                statusFilter == 'Active' ? Icons.bolt : 
                statusFilter == 'Upcoming' ? Icons.event : Icons.archive,
                color: themeColor,
              ),
            ),
            title: Text(match['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("${match['time']} • ${match['players']} Players"),
            trailing: statusFilter == 'History' 
              ? const Icon(Icons.chevron_right) // History usually only needs viewing
              : _buildPopupMenu(context),
          ),
        );
      },
    );
  }

  Widget _buildPopupMenu(BuildContext context) {
    return PopupMenuButton(
      itemBuilder: (context) => [
        const PopupMenuItem(value: 'edit', child: Text("Edit Match")),
        const PopupMenuItem(value: 'cancel', child: Text("Cancel Match", style: TextStyle(color: Colors.red))),
      ],
    );
  }
}