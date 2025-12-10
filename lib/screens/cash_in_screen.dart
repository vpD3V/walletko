import 'package:flutter/material.dart';
import 'package:walletko/screens/cash_in_details_screen.dart';
import 'package:walletko/screens/claim_remittance_screen.dart';
import 'package:walletko/utils/custom_page_route.dart';

class CashInScreen extends StatelessWidget {
  const CashInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cash In'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      backgroundColor: Colors.grey[100],
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildCashInOption(
            context,
            icon: Icons.account_balance,
            title: 'Bank Transfer',
            subtitle: 'Use your bank app to send money.',
            onTap: () {
              Navigator.push(context, FadePageRoute(child: const CashInDetailsScreen(method: 'Bank Transfer')));
            },
          ),
          _buildCashInOption(
            context,
            icon: Icons.store,
            title: 'Over-the-Counter',
            subtitle: 'Pay at partner stores.',
            onTap: () {
              Navigator.push(context, FadePageRoute(child: const CashInDetailsScreen(method: 'Over-the-Counter')));
            },
          ),
          _buildCashInOption(
            context,
            icon: Icons.link,
            title: 'Linked Online Banks',
            subtitle: 'Cash in directly from your bank.',
            onTap: () {
              Navigator.push(context, FadePageRoute(child: const CashInDetailsScreen(method: 'Linked Banks')));
            },
          ),
          _buildCashInOption(
            context,
            icon: Icons.card_giftcard,
            title: 'Remittance',
            subtitle: 'Claim money sent to you.',
            onTap: () {
              Navigator.push(context, FadePageRoute(child: const ClaimRemittanceScreen()));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCashInOption(BuildContext context, {required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return Card(
      elevation: 1.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon, color: Colors.green, size: 40),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
