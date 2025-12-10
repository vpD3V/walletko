import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class CashInDetailsScreen extends StatelessWidget {
  final String method;

  const CashInDetailsScreen({super.key, required this.method});

  Future<void> _simulatePayment(BuildContext context, String title, String details) async {
    final amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) return;

    bool isProcessing = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(title),
              content: Form(
                key: formKey,
                child: TextFormField(
                  controller: amountController,
                  decoration: const InputDecoration(labelText: 'Amount Sent'),
                  keyboardType: TextInputType.number,
                  validator: (value) => value!.isEmpty ? 'Enter an amount' : null,
                ),
              ),
              actions: [
                if (!isProcessing)
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: isProcessing ? null : () async {
                    if (formKey.currentState!.validate()) {
                      setState(() { isProcessing = true; });

                      final amount = double.parse(amountController.text);
                      final userDocRef = FirebaseFirestore.instance.collection('users').doc(currentUser.uid);

                      try {
                        await FirebaseFirestore.instance.runTransaction((transaction) async {
                          final snapshot = await transaction.get(userDocRef);
                          final newBalance = (snapshot.data()!['balance'] ?? 0.0) + amount;
                          transaction.update(userDocRef, {'balance': newBalance});

                          final txRef = userDocRef.collection('transactions').doc();
                          transaction.set(txRef, {
                            'type': 'cash_in',
                            'amount': amount,
                            'details': details,
                            'timestamp': FieldValue.serverTimestamp(),
                          });
                        });

                        Navigator.of(context).popUntil((route) => route.isFirst);
                      } catch (e) {
                        setState(() { isProcessing = false; });
                      }
                    }
                  },
                  child: isProcessing ? const CircularProgressIndicator() : const Text('Confirm'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(method),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      backgroundColor: Colors.grey[100],
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final phoneNumber = user?.phoneNumber ?? 'your registered number';
    final referenceNumber = 'WKO-${DateTime.now().millisecondsSinceEpoch}';

    switch (method) {
      case 'Bank Transfer':
        return Column(
          children: [
            _buildInfoCard(
              icon: Icons.phone_android,
              title: 'Use your WalletKo Number',
              content: 'In your bank app, choose to transfer to WalletKo and enter this mobile number:\n\n$phoneNumber',
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _simulatePayment(context, 'Confirm Bank Transfer', 'Cashed in via Bank Transfer'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('I\'ve Sent the Money (Simulate)'),
              ),
            ),
          ],
        );
      case 'Over-the-Counter':
        return Column(
          children: [
            _buildInfoCard(
              icon: Icons.confirmation_number,
              title: 'Reference Number',
              content: 'Present this reference number to the cashier:\n\n$referenceNumber',
            ),
            const SizedBox(height: 20),
            QrImageView(
              data: referenceNumber,
              version: QrVersions.auto,
              size: 200.0,
            ),
            const Text('Or scan this barcode.'),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _simulatePayment(context, 'Simulate OTC Payment', 'Cashed in via Over-the-Counter'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Simulate Payment'),
              ),
            ),
          ],
        );
      default:
        return _buildInfoCard(
          icon: Icons.info,
          title: 'Coming Soon',
          content: 'This cash-in method will be available soon.',
        );
    }
  }

  Widget _buildInfoCard({required IconData icon, required String title, required String content}) {
    return Card(
      elevation: 2.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Icon(icon, size: 48, color: Colors.green),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(content, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey[700])),
          ],
        ),
      ),
    );
  }
}
