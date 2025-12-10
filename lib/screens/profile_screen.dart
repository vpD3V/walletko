import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:walletko/screens/account_settings_screen.dart';
import 'package:walletko/screens/account_verification_screen.dart';
import 'package:walletko/screens/help_support_screen.dart';
import 'package:walletko/screens/linked_accounts_screen.dart';
import 'package:walletko/screens/login_screen.dart';
import 'package:walletko/screens/my_qr_screen.dart';
import 'package:walletko/screens/notification_settings_screen.dart';
import 'package:walletko/screens/transaction_limits_screen.dart';
import 'package:walletko/utils/custom_page_route.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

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
                final verificationStatus = userData['verificationStatus'] ?? 'Unverified';

                return ListView(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  children: [
                    _buildProfileHeader(context, userData, verificationStatus),
                    const SizedBox(height: 20),

                    // Domain Content
                    _buildSectionTitle('Wallet'),
                    _buildProfileOption(context, Icons.account_balance_wallet_outlined, 'Linked Accounts / Cards', () {
                      Navigator.push(context, FadePageRoute(child: const LinkedAccountsScreen()));
                    }, 0),
                    _buildProfileOption(context, Icons.qr_code_2_outlined, 'My QR Code', () {
                      Navigator.push(context, FadePageRoute(child: const MyQrScreen()));
                    }, 1),
                    _buildProfileOption(context, Icons.rule_outlined, 'Transaction Limits', () {
                      Navigator.push(context, FadePageRoute(child: const TransactionLimitsScreen()));
                    }, 2),
                    
                    const SizedBox(height: 20),

                    // Non-Domain Content
                    _buildSectionTitle('Account & Settings'),
                    _buildProfileOption(context, Icons.person_outline, 'Personal Information', () {
                      Navigator.push(context, FadePageRoute(child: const AccountSettingsScreen()));
                    }, 3),
                    _buildProfileOption(context, Icons.notifications_outlined, 'Notification Preferences', () {
                      Navigator.push(context, FadePageRoute(child: const NotificationSettingsScreen()));
                    }, 4),
                    _buildProfileOption(context, Icons.lock_outline, 'Privacy & Security', null, 5),
                    _buildProfileOption(context, Icons.help_outline, 'Help & Support', () {
                      Navigator.push(context, FadePageRoute(child: const HelpSupportScreen()));
                    }, 6),
                    
                    const Divider(height: 40),
                    _buildLogoutButton(context),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, Map<String, dynamic> userData, String verificationStatus) {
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
          const SizedBox(height: 16),
          if (verificationStatus != 'Fully Verified')
            ElevatedButton(
              onPressed: () {
                Navigator.push(context, FadePageRoute(child: const AccountVerificationScreen()));
              },
              child: const Text('Verify Account'),
            )
          else
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.verified, color: Colors.green),
                SizedBox(width: 8),
                Text('Fully Verified', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ],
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

  Widget _buildProfileOption(BuildContext context, IconData icon, String title, VoidCallback? onTap, int index) {
    return FadeTransition(
      opacity: _animationController,
      child: SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Interval(
              (index / 7), // Adjust this based on the number of items
              1.0,
              curve: Curves.easeOut,
            ),
          ),
        ),
        child: Card(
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
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: TextButton(
        onPressed: _isLoggingOut ? null : () async {
          setState(() {
            _isLoggingOut = true;
          });
          await FirebaseAuth.instance.signOut();
          Navigator.of(context).pushAndRemoveUntil(
            FadePageRoute(child: const LoginScreen()),
            (Route<dynamic> route) => false,
          );
        },
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoggingOut
            ? const CircularProgressIndicator()
            : const Row(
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
