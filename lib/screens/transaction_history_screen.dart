import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionHistoryScreen extends StatelessWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    final NumberFormat currencyFormatter = NumberFormat('#,##0.00', 'en_US');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: userId == null
          ? const Center(child: Text('Please log in to see your history.'))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(userId)
                  .collection('transactions')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text(
                      'No transactions yet.',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  );
                }

                final transactions = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final tx = transactions[index].data() as Map<String, dynamic>;
                    final amount = tx['amount'] as double;
                    final isSender = tx['type'] == 'sent' || tx['type'] == 'bill_payment' || tx['type'] == 'load' || tx['type'] == 'transfer';
                    final timestamp = (tx['timestamp'] as Timestamp).toDate();
                    final formattedDate = DateFormat('MMM d, yyyy hh:mm a').format(timestamp);

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isSender ? Colors.red[100] : Colors.green[100],
                          child: Icon(
                            isSender ? Icons.arrow_upward : Icons.arrow_downward,
                            color: isSender ? Colors.red : Colors.green,
                          ),
                        ),
                        title: Text(
                          tx['details'] ?? 'Transaction',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(formattedDate),
                        trailing: Text(
                          '${isSender ? '-' : '+'} ₱${currencyFormatter.format(amount)}',
                          style: TextStyle(
                            color: isSender ? Colors.red : Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
