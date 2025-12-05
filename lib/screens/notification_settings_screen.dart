import 'package:flutter/material.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _pushNotifications = true;
  bool _smsAlerts = false;
  bool _emailAlerts = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Preferences'),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Push Notifications'),
            subtitle: const Text('Receive alerts directly on your phone.'),
            value: _pushNotifications,
            onChanged: (bool value) {
              setState(() {
                _pushNotifications = value;
              });
            },
          ),
          SwitchListTile(
            title: const Text('SMS Alerts'),
            subtitle: const Text('Get important updates via text message.'),
            value: _smsAlerts,
            onChanged: (bool value) {
              setState(() {
                _smsAlerts = value;
              });
            },
          ),
          SwitchListTile(
            title: const Text('Email Alerts'),
            subtitle: const Text('Receive summaries and receipts in your email.'),
            value: _emailAlerts,
            onChanged: (bool value) {
              setState(() {
                _emailAlerts = value;
              });
            },
          ),
        ],
      ),
    );
  }
}
