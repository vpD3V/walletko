import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:walletko/data/load_promos.dart';
import 'package:walletko/models/load_promo_model.dart';

class LoadScreen extends StatefulWidget {
  const LoadScreen({super.key});

  @override
  State<LoadScreen> createState() => _LoadScreenState();
}

class _LoadScreenState extends State<LoadScreen> {
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  LoadPromo? _selectedPromo;
  String? _selectedNetwork;
  bool _isLoading = false;

  final List<String> _networks = ['Globe', 'TM', 'GOMO', 'Smart', 'TNT', 'DITO'];
  List<LoadPromo> _filteredPromos = [];

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _updateFilteredPromos(String? network) {
    setState(() {
      _selectedNetwork = network;
      _selectedPromo = null; // Reset selected promo when network changes
      if (network != null) {
        _filteredPromos = allLoadPromos.where((promo) => promo.network == network).toList();
      } else {
        _filteredPromos = [];
      }
    });
  }

  Future<void> _buyLoad() async {
    if (!_formKey.currentState!.validate() || _selectedPromo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please complete all fields.')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final amount = _selectedPromo!.price;
    final promoName = _selectedPromo!.name;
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
          'details': 'Bought $promoName for +63${_phoneController.text}',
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
      ),
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  prefixText: '+63 ',
                  prefixIcon: Icon(Icons.phone_android_outlined),
                  counterText: "",
                ),
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                maxLength: 10,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a mobile number.';
                  }
                  if (value.length != 10) {
                    return 'Must be a 10-digit number.';
                  }
                  if (value[0] != '9') {
                    return 'Number must start with 9.';
                  }
                  return null;
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text('Select Network', style: TextStyle(fontSize: 16, color: Colors.grey)),
            ),
            SizedBox(
              height: 50,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                children: _networks.map((network) {
                  final isSelected = _selectedNetwork == network;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: ChoiceChip(
                      label: Text(network),
                      selected: isSelected,
                      onSelected: (selected) => _updateFilteredPromos(selected ? network : null),
                      selectedColor: Theme.of(context).primaryColor,
                      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Text('Select Promo', style: TextStyle(fontSize: 16, color: Colors.grey)),
            ),
            Expanded(
              child: _selectedNetwork == null
                  ? const Center(child: Text('Please select a network first.'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      itemCount: _filteredPromos.length,
                      itemBuilder: (context, index) {
                        final promo = _filteredPromos[index];
                        final isSelected = _selectedPromo == promo;
                        return Card(
                          color: isSelected ? Colors.green[50] : null,
                          child: ListTile(
                            title: Text(promo.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(promo.description),
                            trailing: Text(
                              '₱${currencyFormatter.format(promo.price)}',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            onTap: () {
                              setState(() {
                                _selectedPromo = promo;
                              });
                            },
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _buyLoad,
                        child: const Text('Buy Load'),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
