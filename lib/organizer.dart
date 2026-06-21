import 'package:flutter/material.dart';
import 'package:sportey/analytics.dart';
import 'package:sportey/createMatch.dart';
import 'package:sportey/matches_organizer_view.dart';
import 'package:sportey/tutorails.dart';
import 'package:google_fonts/google_fonts.dart';

class OrganizerDashboard extends StatelessWidget {
  const OrganizerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Console', style: GoogleFonts.poppins()),
        backgroundColor: Colors.blueGrey.shade900,
      ),
      drawer: Drawer(), // Add navigation for Court Management, Payments, etc.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          print("Button Clicked!");
                Navigator.push(
                  context,
               MaterialPageRoute(builder: (context) =>  CreateMatchScreen()),
                    );
        },
        label: Text("Create Match"),
        icon: Icon(Icons.add),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Management Grid
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  adminCard("Active Matches", "5", Icons.sports_tennis, Colors.orange,onTap: () {
    Navigator.push(context, MaterialPageRoute(builder: (context) => AdminMatchList()));
  },),
                  adminCard("Total Players", "124", Icons.people, Colors.blue),
                  adminCard("Revenue", "\$450", Icons.monetization_on, Colors.green,onTap: () {
  Navigator.push(context, MaterialPageRoute(builder: (context) => AdminAnalyticsPage()));
}),
                  adminCard("Pending Approvals", "3", Icons.hourglass_empty, Colors.red,onTap: () {
  Navigator.push(context, MaterialPageRoute(builder: (context) => AdminAnalyticsPage()));
}),
                  adminCard( "Add Tutorial", "Coaching", Icons.school, Colors.blue,onTap: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CreateTutorialScreen()),
    );
  }
),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

Widget adminCard(String title, String value, IconData icon, Color color, {VoidCallback? onTap}) {
  return GestureDetector(
    onTap: onTap, // This enables the click functionality
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 40),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    ),
  );
}
}