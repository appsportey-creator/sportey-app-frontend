import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CreateMatchScreen extends StatefulWidget {
  const CreateMatchScreen({super.key});

  @override
  _CreateMatchScreenState createState() => _CreateMatchScreenState();
}

class _CreateMatchScreenState extends State<CreateMatchScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Form values
  String _skillLevel = 'Intermediate';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('List a New Session', style: GoogleFonts.poppins()),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(20),
          children: [
            Text("Session Details", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            
            // Match Title
            TextFormField(
              decoration: InputDecoration(
                labelText: "Match Title (e.g., Saturday Morning Smashes)",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: Icon(Icons.title),
              ),
            ),
            SizedBox(height: 15),

            // Skill Level Dropdown
            DropdownButtonFormField<String>(
              initialValue: _skillLevel,
              decoration: InputDecoration(
                labelText: "Required Skill Level",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              items: ['Beginner', 'Intermediate', 'Advanced', 'All Levels']
                  .map((label) => DropdownMenuItem(value: label, child: Text(label)))
                  .toList(),
              onChanged: (value) => setState(() => _skillLevel = value!),
            ),
            SizedBox(height: 15),

            // Date and Time Pickers
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    title: Text("Date"),
                    subtitle: Text("${_selectedDate.toLocal()}".split(' ')[0]),
                    leading: Icon(Icons.calendar_today),
                    onTap: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2026),
                      );
                      if (picked != null) setState(() => _selectedDate = picked);
                    },
                  ),
                ),
                Expanded(
                  child: ListTile(
                    title: Text("Time"),
                    subtitle: Text(_selectedTime.format(context)),
                    leading: Icon(Icons.access_time),
                    onTap: () async {
                      TimeOfDay? picked = await showTimePicker(
                        context: context,
                        initialTime: _selectedTime,
                      );
                      if (picked != null) setState(() => _selectedTime = picked);
                    },
                  ),
                ),
              ],
            ),
            SizedBox(height: 15),

            // Slots and Price
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: "Available Slots", border: OutlineInputBorder()),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: "Price per Head", prefixText: "\$ ", border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            SizedBox(height: 30),

            // Submit Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                minimumSize: Size.fromHeight(55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  // Logic to save match to database
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Match Published Successfully!')),
                  );
                  Navigator.pop(context);
                }
              },
              child: Text("PUBLISH MATCH", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}