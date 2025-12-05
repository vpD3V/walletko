import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import intl package
import 'package:walletko/screens/goal_save_screen.dart';
import 'package:walletko/screens/load_screen.dart';
import 'package:walletko/screens/pay_bills_screen.dart';
import 'package:walletko/screens/send_money_screen.dart';
import 'package:walletko/screens/split_bill_screen.dart';
import 'package:walletko/screens/transfer_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  Stream<DocumentSnapshot>? _userStream;

  @override
  void initState() {
    super.initState();
    if (_currentUser != null) {
      _userStream = FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser.uid)
          .snapshots();
    }
  }

  Future<void> _cashIn() async {
    final amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    const double maxCashInAmount = 30000.0; // Define maximum cash-in amount

    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cash In'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Amount',
                prefixText: '₱ ',
              ),
              validator: (value) {
                if (value == null || value.isEmpty || double.tryParse(value) == null || double.parse(value) <= 0) {
                  return 'Please enter a valid amount.';
                }
                if (double.parse(value) > maxCashInAmount) {
                  return 'Maximum cash-in amount is ₱${NumberFormat('#,##0.00').format(maxCashInAmount)}.';
                }
                return null;
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                navigator.pop();
              },
            ),
            ElevatedButton(
              child: const Text('Add Funds'),
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final amount = double.parse(amountController.text);
                  final userDocRef = FirebaseFirestore.instance.collection('users').doc(_currentUser!.uid);

                  await FirebaseFirestore.instance.runTransaction((transaction) async {
                    final snapshot = await transaction.get(userDocRef);
                    final newBalance = (snapshot.data()!['balance'] ?? 0.0) + amount;
                    transaction.update(userDocRef, {'balance': newBalance});

                    final txRef = userDocRef.collection('transactions').doc();
                    transaction.set(txRef, {
                      'type': 'cash_in',
                      'amount': amount,
                      'details': 'Cashed in funds',
                      'timestamp': FieldValue.serverTimestamp(),
                    });
                  });

                  navigator.pop();
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(content: Text('Cash in successful!'), backgroundColor: Colors.green),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: _currentUser == null
          ? const Center(child: Text('Not logged in.'))
          : SafeArea(child: _buildDashboardBody()),
    );
  }

  Widget _buildDashboardBody() {
    final NumberFormat currencyFormatter = NumberFormat('#,##0.00', 'en_US');

    return StreamBuilder<DocumentSnapshot>(
      stream: _userStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Center(child: Text('Could not load user data.'));
        }

        final userData = snapshot.data!.data() as Map<String, dynamic>;
        final balance = userData['balance'] ?? 0.00;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Balance Card
              Card(
                elevation: 2.0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Balance',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '₱ ${currencyFormatter.format(balance)}',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16), // Add some spacing
                          ElevatedButton(
                            onPressed: _cashIn,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: const Text('Cash In'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons Grid
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  _buildActionButton(Icons.send_outlined, 'Send', () {
                     Navigator.push(context, MaterialPageRoute(builder: (context) => const SendMoneyScreen()));
                  }),
                  _buildActionButton(Icons.phone_android_outlined, 'Load', () {
                     Navigator.push(context, MaterialPageRoute(builder: (context) => const LoadScreen()));
                  }),
                  _buildActionButton(Icons.swap_horiz, 'Transfer', () {
                     Navigator.push(context, MaterialPageRoute(builder: (context) => const TransferScreen()));
                  }),
                  _buildActionButton(Icons.receipt_long_outlined, 'Bills', () {
                     Navigator.push(context, MaterialPageRoute(builder: (context) => const PayBillsScreen()));
                  }),
                  _buildActionButton(Icons.savings_outlined, 'GoalSave', () {
                     Navigator.push(context, MaterialPageRoute(builder: (context) => const GoalSaveScreen()));
                  }),
                  _buildActionButton(Icons.call_split_outlined, 'Split Bill', () {
                     Navigator.push(context, MaterialPageRoute(builder: (context) => const SplitBillScreen()));
                  }),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButton(IconData icon, String label, [VoidCallback? onTap]) {
    return Card(
      elevation: 1.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.green, size: 32),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
