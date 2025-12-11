import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class PersonalInformationScreen extends StatelessWidget {
  const PersonalInformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Information'),
      ),
      body: currentUser == null
          ? const Center(child: Text('Not logged in.'))
          : StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('users').doc(currentUser.uid).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || !snapshot.data!.exists) {
                  return const Center(child: Text('User data not found.'));
                }

                final userData = snapshot.data!.data() as Map<String, dynamic>;

                return ListView(
                  padding: const EdgeInsets.all(16.0),
                  children: [
                    _buildInfoTile(
                      context,
                      icon: Icons.person_outline,
                      label: 'Full Name',
                      value: userData['fullName'] ?? 'Not set',
                    ),
                    const Divider(),
                    _buildInfoTile(
                      context,
                      icon: Icons.email_outlined,
                      label: 'Email Address',
                      value: userData['email'] ?? 'Not set',
                    ),
                    const Divider(),
                    _buildInfoTile(
                      context,
                      icon: Icons.phone_outlined,
                      label: 'Phone Number',
                      value: userData['phoneNumber'] ?? 'Not set',
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildInfoTile(BuildContext context, {required IconData icon, required String label, required String value}) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(value, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
