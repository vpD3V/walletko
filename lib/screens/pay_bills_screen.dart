import 'package:flutter/material.dart';
import 'package:walletko/screens/bill_payment_screen.dart';

class PayBillsScreen extends StatelessWidget {
  const PayBillsScreen({super.key});

  // Dummy data for biller categories
  final List<Map<String, dynamic>> _billerCategories = const [
    {'name': 'Electricity', 'icon': Icons.lightbulb},
    {'name': 'Water', 'icon': Icons.water_drop},
    {'name': 'Internet', 'icon': Icons.wifi},
    {'name': 'Telecoms', 'icon': Icons.phone},
    {'name': 'Government', 'icon': Icons.account_balance},
    {'name': 'Credit Card', 'icon': Icons.credit_card},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pay Bills'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: _billerCategories.length,
        itemBuilder: (context, index) {
          final category = _billerCategories[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: Icon(category['icon'], color: Colors.green),
              title: Text(category['name']),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // For simplicity, we'll navigate directly to a generic payment screen.
                // A real app would have another screen to select the specific biller.
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BillPaymentScreen(billerCategory: category['name']),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
