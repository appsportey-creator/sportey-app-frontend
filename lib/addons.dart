import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RentalAddonPage extends StatefulWidget {
  final Map<String, dynamic> match;

  const RentalAddonPage({super.key, required this.match});

  @override
  State<RentalAddonPage> createState() => _RentalAddonPageState();
}

class _RentalAddonPageState extends State<RentalAddonPage> {
  // Inventory Data
  final List<Map<String, dynamic>> _rentals = [
    {'id': 'racket', 'name': 'Pro Carbon Racket', 'price': 5.0, 'icon': Icons.sports_tennis, 'selected': false},
    {'id': 'shoes', 'name': 'Non-marking Shoes', 'price': 3.0, 'icon': Icons.directions_run, 'selected': false},
    {'id': 'shuttle', 'name': 'Tube of 3 Shuttlecocks', 'price': 8.0, 'icon': Icons.sports_tennis, 'selected': false}, // Using a placeholder icon
  ];

  double get _totalPrice {
    double basePrice = 10.0; // Assume base match price
    double rentalTotal = _rentals
        .where((item) => item['selected'])
        .fold(0, (sum, item) => sum + item['price']);
    return basePrice + rentalTotal;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Equipment Rentals", style: GoogleFonts.poppins()),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  "Need gear for the game?",
                  style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  "Select the items you'd like to rent from the organizer.",
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 30),
                
                // Rental List
                ..._rentals.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Container(
                    decoration: BoxDecoration(
                      color: item['selected'] ? Colors.green.shade50 : Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: item['selected'] ? Colors.green : Colors.grey.shade200,
                        width: 2,
                      ),
                    ),
                    child: CheckboxListTile(
                      activeColor: Colors.green,
                      title: Text(item['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("+\$${item['price'].toStringAsFixed(2)}"),
                      secondary: Icon(item['icon'], color: Colors.green.shade700),
                      value: item['selected'],
                      onChanged: (bool? value) {
                        setState(() {
                          item['selected'] = value!;
                        });
                      },
                    ),
                  ),
                )),
              ],
            ),
          ),

          // Bottom Summary Section
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Total Payment", style: TextStyle(fontSize: 16)),
                    Text("\$${_totalPrice.toStringAsFixed(2)}", 
                      style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green.shade700)),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    minimumSize: const Size.fromHeight(55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () {
  // 1. Filter the list to get only what the user selected
  List<Map<String, dynamic>> selectedRentals = _rentals
      .where((item) => item['selected'])
      .toList();

  // 2. Pop back to Match Details and pass the list
  Navigator.pop(context, selectedRentals);
},
                  child: const Text("CONFIRM & JOIN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}