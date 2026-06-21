import 'package:flutter/material.dart';
import 'package:sportey/organizer.dart';
import 'package:sportey/player.dart';


enum UserRole { player, organizer }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  _AuthScreenState createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  // 1. Define the state variable inside the State class
  UserRole selectedRole = UserRole.player;
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          bottom: const TabBar(
            labelColor: Colors.green,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.green,
            tabs: [
              Tab(text: "Login"),
              Tab(text: "Sign Up"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            
            authForm(context, isLogin: true),
            authForm(context,isLogin: false),
          ],
        ),
      ),
    );
  }

Widget authForm(BuildContext context,{required bool isLogin}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            isLogin ? "Welcome Back!" : "Create Account",
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 30),
          
          // Role Selection (Only shows on Sign Up)
          if (!isLogin) ...[
            const Text("I want to:", style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text("Join Games")),
                    selected: selectedRole == UserRole.player,
                    selectedColor: Colors.green.shade100,
                    onSelected: (bool selected) {
                      setState(() { selectedRole = UserRole.player;});
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text("Organize Games")),
                    selected: selectedRole == UserRole.organizer,
                    selectedColor: Colors.green.shade100,
                    onSelected: (bool selected) {
                      setState(() { selectedRole = UserRole.organizer;});
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text("Role selected: ${selectedRole.name}"),
          ],

          TextField(
            decoration: InputDecoration(
              labelText: 'Email', 
              prefixIcon: const Icon(Icons.email_outlined),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))
            ),
          ),
          const SizedBox(height: 15),
          TextField(
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Password', 
              prefixIcon: const Icon(Icons.lock_outline),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))
            ),
          ),
          
          // Extra field for Organizers
          if (!isLogin && selectedRole == UserRole.organizer) ...[
            const SizedBox(height: 15),
            TextField(
              decoration: InputDecoration(
                labelText: 'Organization/Club Name',
                prefixIcon: const Icon(Icons.business),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))
              ),
            ),
          ],

          const SizedBox(height: 30),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              minimumSize: const Size.fromHeight(55),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              // Logic to handle signup based on selectedRole
              if ( selectedRole == UserRole.player) {
                
                   Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) =>  PlayerDashboard()),
                        );
            
              }
              if ( selectedRole == UserRole.organizer) {
                
                   Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) =>  OrganizerDashboard()),
                        );
            
              }
            },
            child: Text(
              isLogin ? "LOGIN" : "REGISTER AS ${selectedRole.name.toUpperCase()}",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
  
  

}