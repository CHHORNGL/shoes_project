import 'package:flutter/material.dart';
import '../main_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const MainScreen(startIndex: 0),
              ),
              (route) => false,
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {},
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 45,
              backgroundImage:
                  AssetImage("assets/images/profile.jpg"),
            ),
            const SizedBox(height: 10),

            const Text(
              "CHHORNG",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 30),

            buildField("Full Name", "CHEA CHEAVCHHORNG"),
            const SizedBox(height: 16),
            buildField("Email Address",
                "cheacheavchhorng@gmail.com"),
            const SizedBox(height: 16),
            buildField("Password", "********",
                obscure: true),
          ],
        ),
      ),
    );
  }

  Widget buildField(String label, String value,
      {bool obscure = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 6),
        TextField(
          enabled: false,
          obscureText: obscure,
          decoration: InputDecoration(
            hintText: value,
            filled: true,
            fillColor: const Color(0xffF4F4F4),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
