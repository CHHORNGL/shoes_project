import 'package:flutter/material.dart';

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Account & Settings")),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.notifications),
            title: Text("Notification Settings"),
          ),
          ListTile(
            leading: Icon(Icons.location_on),
            title: Text("Shipping Address"),
          ),
          ListTile(
            leading: Icon(Icons.payment),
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
