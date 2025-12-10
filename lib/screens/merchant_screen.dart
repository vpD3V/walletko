import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MerchantScreen extends StatelessWidget {
  final String merchantName;

  const MerchantScreen({super.key, required this.merchantName});

  // Dummy product data
  final List<Map<String, dynamic>> _products = const [
    {'name': 'Product A', 'price': 150.00},
    {'name': 'Product B', 'price': 299.50},
    {'name': 'Product C', 'price': 45.00},
    {'name': 'Product D', 'price': 800.00},
  ];

  Future<void> _buyProduct(BuildContext context, String productName, double price) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final userDocRef = FirebaseFirestore.instance.collection('users').doc(currentUser.uid);

    try {
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(userDocRef);
        final newBalance = (snapshot.data()!['balance'] ?? 0.0) - price;
        if (newBalance < 0) throw Exception('Insufficient balance');
        transaction.update(userDocRef, {'balance': newBalance});

        final txRef = userDocRef.collection('transactions').doc();
        transaction.set(txRef, {
          'type': 'purchase',
          'amount': price,
          'details': 'Purchased $productName from $merchantName',
          'timestamp': FieldValue.serverTimestamp(),
        });
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Successfully purchased $productName!'), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Purchase failed: ${e.toString()}'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final NumberFormat currencyFormatter = NumberFormat('#,##0.00', 'en_US');

    return Scaffold(
      appBar: AppBar(
        title: Text(merchantName),
      ),
      body: ListView.builder(
        itemCount: _products.length,
        itemBuilder: (context, index) {
          final product = _products[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              title: Text(product['name']),
              subtitle: Text('₱${currencyFormatter.format(product['price'])}'),
              trailing: ElevatedButton(
                onPressed: () => _buyProduct(context, product['name'], product['price']),
                child: const Text('Buy'),
              ),
            ),
          );
        },
      ),
    );
  }
}
