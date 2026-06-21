// tutorials_list_view.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TutorialsListView extends StatelessWidget {
  final List<Map<String, dynamic>> tutorials = [
    {'title': 'Backhand Mastery', 'coach': 'Coach Lee', 'level': 'Beginner', 'price': '25'},
    {'title': 'Advanced Footwork', 'coach': 'Coach Sarah', 'level': 'Advanced', 'price': '40'},
  ];

  TutorialsListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Learn & Improve", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: tutorials.length,
        itemBuilder: (context, index) {
          final item = tutorials[index];
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              contentPadding: const EdgeInsets.all(15),
              leading: CircleAvatar(
                backgroundColor: Colors.blue.shade100,
                child: const Icon(Icons.menu_book, color: Colors.blue),
              ),
              title: Text(item['title'], style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("with ${item['coach']} • ${item['level']}"),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("\$${item['price']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                  const Text("per class", style: TextStyle(fontSize: 10)),
                ],
              ),
              onTap: () {
                // Link to a Tutorial Detail page here
              },
            ),
          );
        },
      ),
    );
  }
}