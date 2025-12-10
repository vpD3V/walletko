import 'package:flutter/material.dart';
import 'package:walletko/screens/loan_application_screen.dart';
import 'package:walletko/utils/custom_page_route.dart';

class CreditScreen extends StatelessWidget {
  const CreditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WalletKo Credit'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      backgroundColor: Colors.grey[100],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCreditCard(
              context,
              title: 'WalletKo Credit',
              subtitle: 'Your pre-approved credit line for QR payments, bills, and more.',
              limit: 'Up to ₱10,000',
              icon: Icons.credit_score,
              color: Colors.blue,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('WalletKo Credit feature is coming soon!')),
                );
              },
            ),
            const SizedBox(height: 16),
            _buildCreditCard(
              context,
              title: 'WalletKo Loan',
              subtitle: 'Get a cash loan of up to ₱50,000 instantly.',
              limit: 'Cash Loan',
              icon: Icons.money,
              color: Colors.orange,
              onPressed: () {
                Navigator.push(context, FadePageRoute(child: const LoanApplicationScreen()));
              },
            ),
            const SizedBox(height: 16),
            _buildCreditCard(
              context,
              title: 'WalletKo Gives',
              subtitle: 'Buy now, pay later at partner merchants.',
              limit: 'Installments',
              icon: Icons.shopping_bag,
              color: Colors.purple,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('WalletKo Gives feature is coming soon!')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreditCard(BuildContext context, {required String title, required String subtitle, required String limit, required IconData icon, required Color color, required VoidCallback onPressed}) {
    return Card(
      elevation: 2.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 32),
                const SizedBox(width: 12),
                Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Text(subtitle, style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(limit, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
                ElevatedButton(
                  onPressed: onPressed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: Text(title == 'WalletKo Loan' ? 'Apply Now' : 'Learn More'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
