import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ClaimRemittanceScreen extends StatefulWidget {
  const ClaimRemittanceScreen({super.key});

  @override
  State<ClaimRemittanceScreen> createState() => _ClaimRemittanceScreenState();
}

class _ClaimRemittanceScreenState extends State<ClaimRemittanceScreen> {
  final _referenceNumberController = TextEditingController();
  final _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _claimRemittance() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final amount = double.parse(_amountController.text);
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) return;

    final userDocRef = FirebaseFirestore.instance.collection('users').doc(currentUser.uid);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(userDocRef);
      final newBalance = (snapshot.data()!['balance'] ?? 0.0) + amount;
      transaction.update(userDocRef, {'balance': newBalance});

      final txRef = userDocRef.collection('transactions').doc();
      transaction.set(txRef, {
        'type': 'cash_in',
        'amount': amount,
        'details': 'Claimed remittance with ref: ${_referenceNumberController.text}',
        'timestamp': FieldValue.serverTimestamp(),
      });
    });

    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Claim Remittance'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _referenceNumberController,
                decoration: const InputDecoration(labelText: 'Reference Number'),
                validator: (value) => value!.isEmpty ? 'Enter reference number' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Enter amount' : null,
              ),
              const Spacer(),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _claimRemittance,
                    child: const Text('Claim'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
