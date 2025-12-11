import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:walletko/screens/re_authenticate_screen.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  final _fullNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    if (_currentUser != null) {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(_currentUser.uid).get();
      if (mounted) {
        _fullNameController.text = userDoc.data()?['fullName'] ?? '';
      }
    }
  }

  Future<void> _updateProfile() async {
    if (_formKey.currentState!.validate()) {
      await FirebaseFirestore.instance.collection('users').doc(_currentUser!.uid).update({
        'fullName': _fullNameController.text,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile Updated!')));
      }
    }
  }

  Future<void> _resetPassword() async {
    if (_currentUser?.email != null) {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: _currentUser!.email!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password reset link sent to your email.')),
        );
      }
    }
  }

  Future<void> _deleteAccount() async {
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    bool confirmDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text('Are you sure you want to delete your account? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => navigator.pop(false), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => navigator.pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ) ?? false;

    if (!confirmDelete) return;

    if (_currentUser == null) {
      scaffoldMessenger.showSnackBar(const SnackBar(content: Text('No user logged in.'), backgroundColor: Colors.red));
      return;
    }

    try {
      // 1. Delete user data from Firestore
      final userDocRef = FirebaseFirestore.instance.collection('users').doc(_currentUser.uid);
      
      // Delete subcollections (transactions, goals, linked_accounts)
      await _deleteCollection(userDocRef.collection('transactions'));
      await _deleteCollection(userDocRef.collection('goals'));
      await _deleteCollection(userDocRef.collection('linked_accounts'));

      // Delete the user document itself
      await userDocRef.delete();

      // 2. Delete user from Firebase Authentication
      await _currentUser.delete();

      scaffoldMessenger.showSnackBar(const SnackBar(content: Text('Account deleted successfully.'), backgroundColor: Colors.green));
      // AuthWrapper will handle navigation to login screen after user deletion
    } on FirebaseAuthException catch (e) {
      scaffoldMessenger.showSnackBar(SnackBar(content: Text('Failed to delete account: ${e.message}'), backgroundColor: Colors.red));
    } catch (e) {
      scaffoldMessenger.showSnackBar(SnackBar(content: Text('An unexpected error occurred: ${e.toString()}'), backgroundColor: Colors.red));
    }
  }

  // Helper function to delete subcollections
  Future<void> _deleteCollection(CollectionReference collectionRef) async {
    final snapshot = await collectionRef.get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Account Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _fullNameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (value) => value!.isEmpty ? 'Please enter your full name' : null,
              ),
              const   SizedBox(height: 20),
              ElevatedButton(
                onPressed: _updateProfile,
                child: const Text('Update Profile'),
              ),
              const Divider(height: 40),
              ListTile(
                leading: const Icon(Icons.pin),
                title: const Text('Change PIN'),
                subtitle: const Text('Update your 6-digit transaction PIN'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ReAuthenticateScreen()),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.password),
                title: const Text('Reset Password'),
                subtitle: const Text('Send a password reset link to your email'),
                onTap: _resetPassword,
              ),
              const Divider(height: 40),
              ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                title: const Text('Delete Account', style: TextStyle(color: Colors.red)),
                subtitle: const Text('Permanently delete your account and all data'),
                onTap: _deleteAccount,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
