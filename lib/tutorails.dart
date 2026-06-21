import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CreateTutorialScreen extends StatefulWidget {
  const CreateTutorialScreen({super.key});

  @override
  _CreateTutorialScreenState createState() => _CreateTutorialScreenState();
}

class _CreateTutorialScreenState extends State<CreateTutorialScreen> {
  final _formKey = GlobalKey<FormState>();
  String _difficulty = 'Beginner';
  String _lessonFocus = 'Fundamentals';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('New Tutorial Class', style: GoogleFonts.poppins()),
        backgroundColor: Colors.blue.shade800, // Different color to distinguish from matches
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text("Class Information", 
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // Class Title
            TextFormField(
              decoration: InputDecoration(
                labelText: "Class Title (e.g., Master the Smash)",
                prefixIcon: const Icon(Icons.school),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 15),

            // Lesson Focus Dropdown
            DropdownButtonFormField<String>(
              initialValue: _lessonFocus,
              decoration: InputDecoration(
                labelText: "Lesson Focus",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: ['Fundamentals', 'Footwork', 'Power Smashes', 'Net Play', 'Strategy']
                  .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                  .toList(),
              onChanged: (val) => setState(() => _lessonFocus = val!),
            ),
            const SizedBox(height: 15),

            // Difficulty Level
            const Text("Target Student Level:", style: TextStyle(fontWeight: FontWeight.bold)),
            Row(
              children: ['Beginner', 'Intermediate', 'Advanced'].map((level) {
                return Expanded(
                  child: RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(level, style: const TextStyle(fontSize: 12)),
                    value: level,
                    groupValue: _difficulty,
                    onChanged: (val) => setState(() => _difficulty = val!),
                  ),
                );
              }).toList(),
            ),

            const Divider(height: 40),

            // Coach Details
            Text("Coach Details", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextFormField(
              decoration: InputDecoration(
                labelText: "Coach Name",
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 15),

            // Price and Duration
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Duration (mins)", border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: TextFormField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Price", prefixText: "\$ ", border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // Publish Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade800,
                minimumSize: const Size.fromHeight(55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Tutorial Class Listed!')),
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text("LIST CLASS", 
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}