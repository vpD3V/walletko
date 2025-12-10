import 'package:flutter/material.dart';
import 'package:walletko/screens/merchant_screen.dart';
import 'package:walletko/utils/custom_page_route.dart';

class WalletKoMallScreen extends StatelessWidget {
  const WalletKoMallScreen({super.key});

  // Dummy data for merchants per category
  final Map<String, List<String>> _merchants = const {
    'Food': ['Jollibee', 'McDonald\'s', 'Chowking'],
    'Shopping': ['SM Store', 'Lazada', 'Shopee'],
    'Gaming': ['Steam', 'Razer Gold', 'Codashop'],
    'Health': ['Mercury Drug', 'Watsons'],
    'Travel': ['Cebu Pacific', 'Philippine Airlines'],
    'More': ['More Merchants Coming Soon'],
  };

  void _showMerchants(BuildContext context, String category) {
    final categoryMerchants = _merchants[category] ?? [];

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return ListView.builder(
          itemCount: categoryMerchants.length,
          itemBuilder: (context, index) {
            final merchant = categoryMerchants[index];
            return ListTile(
              title: Text(merchant),
              onTap: () {
                Navigator.pop(context);
                if (merchant.contains('Coming Soon')) return;
                Navigator.push(
                  context,
                  FadePageRoute(child: MerchantScreen(merchantName: merchant)),
                );
              },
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
        title: const Text('WalletKo Mall'),
      ),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16.0),
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          _buildMallCategory(context, Icons.fastfood, 'Food'),
          _buildMallCategory(context, Icons.shopping_bag, 'Shopping'),
          _buildMallCategory(context, Icons.gamepad, 'Gaming'),
          _buildMallCategory(context, Icons.medical_services, 'Health'),
          _buildMallCategory(context, Icons.travel_explore, 'Travel'),
          _buildMallCategory(context, Icons.more_horiz, 'More'),
        ],
      ),
    );
  }

  Widget _buildMallCategory(BuildContext context, IconData icon, String label) {
    return Card(
      elevation: 2.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showMerchants(context, label),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: Colors.green),
            const SizedBox(height: 12),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
