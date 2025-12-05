import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:walletko/screens/account_settings_screen.dart';
import 'package:walletko/screens/help_support_screen.dart';
import 'package:walletko/screens/linked_accounts_screen.dart';
import 'package:walletko/screens/my_qr_screen.dart';
import 'package:walletko/screens/notification_settings_screen.dart';
import 'package:walletko/screens/transaction_limits_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: currentUser == null
          ? const Center(child: Text('Not logged in.'))
          : StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance.collection('users').doc(currentUser.uid).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.data() == null) {
                  return const Center(child: Text('User data not found.'));
                }

                final userData = snapshot.data!.data() as Map<String, dynamic>;

                return ListView(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  children: [
                    _buildProfileHeader(userData),
                    const SizedBox(height: 20),

                    // Domain Content
                    _buildSectionTitle('Wallet'),
                    _buildProfileOption(context, Icons.account_balance_wallet_outlined, 'Linked Accounts / Cards', () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const LinkedAccountsScreen()));
                    }),
                    _buildProfileOption(context, Icons.qr_code_2_outlined, 'My QR Code', () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const MyQrScreen()));
                    }),
                    _buildProfileOption(context, Icons.rule_outlined, 'Transaction Limits', () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const TransactionLimitsScreen()));
                    }),
                    
                    const SizedBox(height: 20),

                    // Non-Domain Content
                    _buildSectionTitle('Account & Settings'),
                    _buildProfileOption(context, Icons.person_outline, 'Personal Information', () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const AccountSettingsScreen()));
                    }),
                    _buildProfileOption(context, Icons.notifications_outlined, 'Notification Preferences', () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationSettingsScreen()));
                    }),
                    _buildProfileOption(context, Icons.lock_outline, 'Privacy & Security'),
                    _buildProfileOption(context, Icons.help_outline, 'Help & Support', () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const HelpSupportScreen()));
                    }),
                    
                    const Divider(height: 40),
                    _buildLogoutButton(context),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildProfileHeader(Map<String, dynamic> userData) {
    return Container(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          const CircleAvatar(
            radius: 50,
            backgroundColor: Colors.green,
            child: Icon(Icons.person, size: 50, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(
            userData['fullName'] ?? 'No Name',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            userData['email'] ?? 'No Email',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.grey[600],
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildProfileOption(BuildContext context, IconData icon, String title, [VoidCallback? onTap]) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: Colors.grey[700]),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap ?? () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title feature coming soon!')),
          );
        },
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: TextButton(
        onPressed: () async {
          await FirebaseAuth.instance.signOut();
          // AuthWrapper will handle navigation
        },
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, color: Colors.red),
            SizedBox(width: 8),
            Text(
              'Logout',
              style: TextStyle(color: Colors.red, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
