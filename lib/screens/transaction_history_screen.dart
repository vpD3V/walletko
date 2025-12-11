import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  int _transactionCount = 0;
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    final NumberFormat currencyFormatter = NumberFormat('#,##0.00', 'en_US');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
      ),
      body: userId == null
          ? const Center(child: Text('Please log in to see your history.'))
          : RefreshIndicator(
              onRefresh: _refreshData,
              child: StreamBuilder<QuerySnapshot>(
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

                  // In-app notification logic
                  if (!_isFirstLoad && snapshot.data!.docs.length > _transactionCount) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('You have a new transaction!')),
                      );
                    });
                  }
                  _transactionCount = snapshot.data!.docs.length;
                  _isFirstLoad = false;

                  final transactions = snapshot.data!.docs;

                  return ListView.builder(
                    padding: const EdgeInsets.all(8.0),
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final tx = transactions[index].data() as Map<String, dynamic>;
                      final amount = tx['amount'] as double;
                      final isSender = tx['type'] == 'sent' || tx['type'] == 'bill_payment' || tx['type'] == 'load' || tx['type'] == 'transfer';
                      final timestamp = (tx['timestamp'] as Timestamp).toDate();
                      final formattedDate = DateFormat('MMM d, yyyy hh:mm a').format(timestamp);

                      return FadeTransition(
                        opacity: _animationController,
                        child: SlideTransition(
                          position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
                            CurvedAnimation(
                              parent: _animationController,
                              curve: Interval(
                                (index / transactions.length),
                                1.0,
                                curve: Curves.easeOut,
                              ),
                            ),
                          ),
                          child: Card(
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
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
    );
  }
}
