import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SendMoneyScreen extends StatefulWidget {
  final String? initialEmail;

  const SendMoneyScreen({super.key, this.initialEmail});

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  late final TextEditingController _recipientEmailController;
  final _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _recipientEmailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _recipientEmailController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _sendMoney() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final recipientEmail = _recipientEmailController.text.trim();
    final amount = double.tryParse(_amountController.text);
    final currentUser = FirebaseAuth.instance.currentUser;

    if (amount == null || amount <= 0) {
      _showError('Please enter a valid amount.');
      return;
    }

    if (currentUser == null) {
      _showError('You must be logged in to send money.');
      return;
    }
    
    if (currentUser.email == recipientEmail) {
      _showError('You cannot send money to yourself.');
      return;
    }

    final usersRef = FirebaseFirestore.instance.collection('users');

    try {
      final recipientQuery = await usersRef.where('email', isEqualTo: recipientEmail).limit(1).get();

      if (recipientQuery.docs.isEmpty) {
        _showError('Recipient not found.');
        return;
      }

      final recipientDoc = recipientQuery.docs.first;
      final senderDocRef = usersRef.doc(currentUser.uid);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final senderSnapshot = await transaction.get(senderDocRef);
        final recipientSnapshot = await transaction.get(recipientDoc.reference);

        if (!senderSnapshot.exists || !recipientSnapshot.exists) {
          throw Exception("User data not found.");
        }

        final senderData = senderSnapshot.data() as Map<String, dynamic>;
        final senderBalance = (senderData['balance'] ?? 0.0).toDouble();

        if (senderBalance < amount) {
          throw Exception('Insufficient balance.');
        }

        final recipientData = recipientSnapshot.data() as Map<String, dynamic>;

        transaction.update(senderDocRef, {'balance': senderBalance - amount});
        transaction.update(recipientDoc.reference, {'balance': (recipientData['balance'] ?? 0.0) + amount});

        final senderTxRef = senderDocRef.collection('transactions').doc();
        transaction.set(senderTxRef, {
          'type': 'sent',
          'amount': amount,
          'details': 'Sent to ${recipientData['fullName'] ?? recipientEmail}',
          'timestamp': FieldValue.serverTimestamp(),
        });

        final recipientTxRef = recipientDoc.reference.collection('transactions').doc();
        transaction.set(recipientTxRef, {
          'type': 'received',
          'amount': amount,
          'details': 'Received from ${senderData['fullName'] ?? 'a user'}' ,
          'timestamp': FieldValue.serverTimestamp(),
        });
      });

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Money sent successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }

    } catch (e) {
      _showError('Failed to send money: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final NumberFormat currencyFormatter = NumberFormat('#,##0.00', 'en_US');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Send Money'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'To',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _recipientEmailController,
                decoration: InputDecoration(
                  hintText: 'Recipient\'s Email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.isEmpty || !value.contains('@')) {
                    return 'Please enter a valid email.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Amount',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  hintText: '₱ ${currencyFormatter.format(0)}', // Hint with formatted zero
                  prefixIcon: const Icon(Icons.money),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty || double.tryParse(value) == null || double.parse(value) <= 0) {
                    return 'Please enter a valid amount.';
                  }
                  return null;
                },
              ),
              const Spacer(),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _sendMoney,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Send', style: TextStyle(fontSize: 18)),
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
