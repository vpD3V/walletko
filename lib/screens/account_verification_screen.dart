import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AccountVerificationScreen extends StatefulWidget {
  const AccountVerificationScreen({super.key});

  @override
  State<AccountVerificationScreen> createState() => _AccountVerificationScreenState();
}

class _AccountVerificationScreenState extends State<AccountVerificationScreen> {
  bool _idUploaded = false;
  bool _selfieTaken = false;

  Future<void> _submitForVerification() async {
    if (!_idUploaded || !_selfieTaken) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload an ID and take a selfie.')),
      );
      return;
    }

    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    // In a real app, you would upload the images to Firebase Storage
    // and then trigger a backend function for verification.
    // Here, we'll just simulate the process by updating the user's status.

    await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).update({
      'verificationStatus': 'Fully Verified',
    });

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verification submitted! Your account is now fully verified.'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Verification'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildStep(
              icon: Icons.credit_card,
              title: 'Upload a Valid ID',
              subtitle: 'Upload a clear photo of a government-issued ID.',
              isCompleted: _idUploaded,
              onTap: () => setState(() => _idUploaded = true),
            ),
            const SizedBox(height: 16),
            _buildStep(
              icon: Icons.camera_alt,
              title: 'Take a Selfie',
              subtitle: 'Take a live selfie to match your ID photo.',
              isCompleted: _selfieTaken,
              onTap: () => setState(() => _selfieTaken = true),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitForVerification,
                child: const Text('Submit for Verification'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep({required IconData icon, required String title, required String subtitle, required bool isCompleted, required VoidCallback onTap}) {
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 40),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: isCompleted
            ? const Icon(Icons.check_circle, color: Colors.green)
            : ElevatedButton(onPressed: onTap, child: const Text('Upload')),
      ),
    );
  }
}
