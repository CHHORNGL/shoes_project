import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Account & Settings")),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(LucideIcons.bell, color: Colors.blue),
            title: Text("Notification Settings"),
          ),
          ListTile(
            leading: Icon(LucideIcons.mapPin, color: Colors.blue),
            title: Text("Shipping Address"),
          ),
          ListTile(
            leading: Icon(LucideIcons.creditCard, color: Colors.blue),
            title: Text("Payment Info"),
          ),
          Divider(),
          SwitchListTile(
            title: Text("Enable Push Notifications"),
            value: true,
            onChanged: null,
          ),
          SwitchListTile(
            title: Text("Dark Mode"),
            value: false,
            onChanged: null,
          ),
        ],
      ),
    );
  }
}
