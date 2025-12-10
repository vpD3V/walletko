import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class BillPaymentScreen extends StatefulWidget {
  final String billerCategory;

  const BillPaymentScreen({super.key, required this.billerCategory});

  @override
  State<BillPaymentScreen> createState() => _BillPaymentScreenState();
}

class _BillPaymentScreenState extends State<BillPaymentScreen> {
  final _accountNumberController = TextEditingController();
  final _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String? _selectedInternetProvider;
  final List<String> _internetProviders = ['PLDT', 'Converge', 'Globe Fiber', 'Sky Fiber'];

  @override
  void dispose() {
    _accountNumberController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _payBill() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final amount = double.tryParse(_amountController.text);
    final currentUser = FirebaseAuth.instance.currentUser;

    if (amount == null || amount <= 0) {
      _showError('Please enter a valid amount.');
      return;
    }

    if (currentUser == null) {
      _showError('You must be logged in to pay bills.');
      return;
    }

    final userDocRef = FirebaseFirestore.instance.collection('users').doc(currentUser.uid);

    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final userSnapshot = await transaction.get(userDocRef);

        if (!userSnapshot.exists) {
          throw Exception("User data not found.");
        }

        final userData = userSnapshot.data() as Map<String, dynamic>;
        final userBalance = (userData['balance'] ?? 0.0).toDouble();

        if (userBalance < amount) {
          throw Exception('Insufficient balance.');
        }

        transaction.update(userDocRef, {'balance': userBalance - amount});

        String details = 'Paid bill for ${widget.billerCategory}';
        if (widget.billerCategory == 'Internet' && _selectedInternetProvider != null) {
          details = 'Paid $_selectedInternetProvider bill for Account No. ${_accountNumberController.text}';
        } else {
          details = 'Paid ${widget.billerCategory} bill for Account No. ${_accountNumberController.text}';
        }

        final txRef = userDocRef.collection('transactions').doc();
        transaction.set(txRef, {
          'type': 'bill_payment',
          'amount': amount,
          'details': details,
          'timestamp': FieldValue.serverTimestamp(),
        });
      });

      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bill paid successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }

    } catch (e) {
      _showError('Failed to pay bill: ${e.toString()}');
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

  Widget _buildSpecificFields() {
    switch (widget.billerCategory) {
      case 'Electricity':
        return TextFormField(
          controller: _accountNumberController,
          decoration: const InputDecoration(labelText: 'Meralco Customer Account Number (CAN)'),
          keyboardType: TextInputType.number,
          validator: (value) => value!.isEmpty ? 'Please enter your CAN' : null,
        );
      case 'Internet':
        return Column(
          children: [
            DropdownButtonFormField<String>(
              initialValue: _selectedInternetProvider,
              decoration: const InputDecoration(labelText: 'Select Provider'),
              items: _internetProviders.map((String provider) {
                return DropdownMenuItem<String>(value: provider, child: Text(provider));
              }).toList(),
              onChanged: (newValue) {
                setState(() {
                  _selectedInternetProvider = newValue;
                });
              },
              validator: (value) => value == null ? 'Please select a provider' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _accountNumberController,
              decoration: const InputDecoration(labelText: 'Account Number'),
              keyboardType: TextInputType.number,
              validator: (value) => value!.isEmpty ? 'Please enter account number' : null,
            ),
          ],
        );
      default:
        return TextFormField(
          controller: _accountNumberController,
          decoration: const InputDecoration(labelText: 'Account Number'),
          validator: (value) => value!.isEmpty ? 'Please enter account number' : null,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Pay for ${widget.billerCategory}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildSpecificFields(),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Amount', prefixText: '₱ '),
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
                const CircularProgressIndicator()
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _payBill,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Pay Bill'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
