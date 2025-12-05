import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TransactionLimitsScreen extends StatelessWidget {
  const TransactionLimitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final NumberFormat currencyFormatter = NumberFormat('#,##0.00', 'en_US');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Limits'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _LimitCard(
            title: 'Daily In-Flow Limit',
            limit: currencyFormatter.format(100000.00),
            description: 'Maximum amount you can receive daily.',
          ),
          _LimitCard(
            title: 'Daily Out-Flow Limit',
            limit: currencyFormatter.format(100000.00),
            description: 'Maximum amount you can send daily.',
          ),
          _LimitCard(
            title: 'Monthly Limit',
            limit: currencyFormatter.format(500000.00),
            description: 'Total transaction limit for the month.',
          ),
        ],
      ),
    );
  }
}

class _LimitCard extends StatelessWidget {
  final String title;
  final String limit;
  final String description;

  const _LimitCard({required this.title, required this.limit, required this.description});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('₱ $limit', style: const TextStyle(fontSize: 24, color: Colors.green, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(description, style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}
