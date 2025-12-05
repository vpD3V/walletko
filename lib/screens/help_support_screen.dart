import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: const [
          ExpansionTile(
            title: Text('How do I cash in?'),
            children: <Widget>[
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('You can cash in through linked bank accounts, credit/debit cards, or over-the-counter partners.'),
              ),
            ],
          ),
          ExpansionTile(
            title: Text('Is my money safe?'),
            children: <Widget>[
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Yes, your account is secured with multiple layers of protection, including a password and optional two-factor authentication.'),
              ),
            ],
          ),
          ExpansionTile(
            title: Text('How do I reset my password?'),
            children: <Widget>[
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('You can reset your password from the Account Settings page. A reset link will be sent to your registered email.'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
