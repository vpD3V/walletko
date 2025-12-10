import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LoanApplicationScreen extends StatefulWidget {
  const LoanApplicationScreen({super.key});

  @override
  State<LoanApplicationScreen> createState() => _LoanApplicationScreenState();
}

class _LoanApplicationScreenState extends State<LoanApplicationScreen> {
  double _loanAmount = 5000;
  int _repaymentTerm = 3; // in months
  final double _maxLoanAmount = 50000;
  final double _interestRate = 0.05; // 5% per month

  double get _monthlyPayment {
    final totalInterest = _loanAmount * _interestRate * _repaymentTerm;
    final totalRepayment = _loanAmount + totalInterest;
    return totalRepayment / _repaymentTerm;
  }

  Future<void> _confirmLoan() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final userDocRef = FirebaseFirestore.instance.collection('users').doc(currentUser.uid);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(userDocRef);
      final newBalance = (snapshot.data()!['balance'] ?? 0.0) + _loanAmount;
      transaction.update(userDocRef, {'balance': newBalance});

      final txRef = userDocRef.collection('transactions').doc();
      transaction.set(txRef, {
        'type': 'loan_disbursement',
        'amount': _loanAmount,
        'details': 'WalletKo Loan disbursed',
        'timestamp': FieldValue.serverTimestamp(),
      });
    });

    if (mounted) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Loan disbursed successfully!'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final NumberFormat currencyFormatter = NumberFormat('#,##0.00', 'en_US');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Apply for a Loan'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Loan Amount', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('₱${currencyFormatter.format(_loanAmount)}', style: const TextStyle(fontSize: 32, color: Colors.green, fontWeight: FontWeight.bold)),
            Slider(
              value: _loanAmount,
              min: 1000,
              max: _maxLoanAmount,
              divisions: 49,
              label: currencyFormatter.format(_loanAmount),
              onChanged: (double value) {
                setState(() {
                  _loanAmount = value;
                });
              },
            ),
            const SizedBox(height: 24),
            const Text('Repayment Term', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            DropdownButton<int>(
              value: _repaymentTerm,
              isExpanded: true,
              items: [3, 6, 9, 12].map((int value) {
                return DropdownMenuItem<int>(
                  value: value,
                  child: Text('$value months'),
                );
              }).toList(),
              onChanged: (int? newValue) {
                setState(() {
                  _repaymentTerm = newValue!;
                });
              },
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Monthly Payment:', style: TextStyle(fontSize: 16)),
                Text('₱${currencyFormatter.format(_monthlyPayment)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _confirmLoan,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Confirm Loan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
