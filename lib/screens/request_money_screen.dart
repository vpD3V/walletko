import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RequestMoneyScreen extends StatefulWidget {
  const RequestMoneyScreen({super.key});

  @override
  State<RequestMoneyScreen> createState() => _RequestMoneyScreenState();
}

class _RequestMoneyScreenState extends State<RequestMoneyScreen> {
  final _recipientEmailController = TextEditingController();
  final _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<void> _sendRequest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() { _isLoading = true; });

    try {
      final recipientEmail = _recipientEmailController.text.trim();
      final amount = double.parse(_amountController.text);
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        _showError("You must be logged in.");
        return;
      }

      final usersRef = FirebaseFirestore.instance.collection('users');
      final recipientQuery = await usersRef.where('email', isEqualTo: recipientEmail).limit(1).get();

      if (recipientQuery.docs.isEmpty) {
        _showError("Recipient not found.");
        return;
      }

      final recipientDoc = recipientQuery.docs.first;
      
      await recipientDoc.reference.collection('payment_requests').add({
        'requesterId': currentUser.uid,
        'requesterEmail': currentUser.email,
        'requesterName': currentUser.displayName ?? 'A WalletKo User',
        'amount': amount,
        'status': 'pending',
        'timestamp': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Request sent successfully!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      _showError("Failed to send request. Please try again.");
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
      setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Request Money')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _recipientEmailController,
                decoration: const InputDecoration(labelText: 'Request from (Email)'),
                validator: (value) => value!.isEmpty ? 'Enter an email' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Amount', prefixText: '₱ '),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount.';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null) {
                    return 'Please enter a valid number.';
                  }
                  if (amount <= 0) {
                    return 'Amount must be greater than zero.';
                  }
                  if (amount > 30000) {
                    return 'Maximum request amount is ₱30,000.';
                  }
                  return null;
                },
              ),
              const Spacer(),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _sendRequest,
                    child: const Text('Send Request'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
