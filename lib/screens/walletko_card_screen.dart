import 'package:flutter/material.dart';

class WalletKoCardScreen extends StatefulWidget {
  const WalletKoCardScreen({super.key});

  @override
  State<WalletKoCardScreen> createState() => _WalletKoCardScreenState();
}

class _WalletKoCardScreenState extends State<WalletKoCardScreen> {
  bool _showDetails = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WalletKo Card'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Virtual Card
            AspectRatio(
              aspectRatio: 1.586, // Standard credit card aspect ratio
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [Colors.green, Colors.teal],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('WalletKo', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text(
                        _showDetails ? '1234 5678 9101 1121' : '**** **** **** 1121',
                        style: const TextStyle(color: Colors.white, fontSize: 24, letterSpacing: 2),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Text('VALID\nTHRU', style: TextStyle(color: Colors.white70, fontSize: 8)),
                          const SizedBox(width: 8),
                          Text(_showDetails ? '12/28' : '**/**', style: const TextStyle(color: Colors.white, fontSize: 16)),
                          const Spacer(),
                          Text('CVV: ${_showDetails ? "123" : "***"}', style: const TextStyle(color: Colors.white, fontSize: 16)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Show/Hide Details Button
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _showDetails = !_showDetails;
                });
              },
              icon: Icon(_showDetails ? Icons.visibility_off : Icons.visibility),
              label: Text(_showDetails ? 'Hide Details' : 'Show Details'),
            ),
            const Divider(height: 40),
            // Card Controls
            _buildControlOption(Icons.lock, 'Lock Card', true),
            _buildControlOption(Icons.credit_card, 'Set Spending Limits', false),
          ],
        ),
      ),
    );
  }

  Widget _buildControlOption(IconData icon, String title, bool initialValue) {
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(title),
      value: initialValue,
      onChanged: (bool value) {
        // TODO: Implement logic
      },
    );
  }
}
