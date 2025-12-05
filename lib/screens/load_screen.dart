import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LoadScreen extends StatefulWidget {
  const LoadScreen({super.key});

  @override
  State<LoadScreen> createState() => _LoadScreenState();
}

class _LoadScreenState extends State<LoadScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  double? _selectedLoadAmount;
  bool _isLoading = false;

  final List<double> _loadAmounts = [10.0, 20.0, 50.0, 100.0, 200.0, 300.0];

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _buyLoad() async {
    if (!_formKey.currentState!.validate() || _selectedLoadAmount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final amount = _selectedLoadAmount!;
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      _showError('You must be logged in to buy load.');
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

        final txRef = userDocRef.collection('transactions').doc();
        transaction.set(txRef, {
          'type': 'load',
          'amount': amount,
          'details': 'Bought load for +63${_phoneController.text}',
          'timestamp': FieldValue.serverTimestamp(),
        });
      });

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Load purchased successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }

    } catch (e) {
      _showError('Failed to buy load: ${e.toString()}');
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
        title: const Text('Buy Load'),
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
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'Mobile Number',
                  prefixText: '+63 ',
                  prefixIcon: const Icon(Icons.phone_android_outlined),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                keyboardType: TextInputType.phone,
                maxLength: 10,
                validator: (value) {
                  if (value == null || value.isEmpty || value.length != 10) {
                    return 'Please enter a valid 10-digit number.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Text('Select Load Amount', style: TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: _loadAmounts.map((amount) {
                  final isSelected = _selectedLoadAmount == amount;
                  return ChoiceChip(
                    label: Text('₱${currencyFormatter.format(amount)}'),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedLoadAmount = selected ? amount : null;
                      });
                    },
                    selectedColor: Colors.green,
                    labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
                  );
                }).toList(),
              ),
              const Spacer(),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _buyLoad,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Buy Load', style: TextStyle(fontSize: 18)),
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
