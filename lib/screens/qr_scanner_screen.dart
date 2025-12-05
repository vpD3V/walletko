import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:platform/platform.dart';
import 'package:walletko/screens/send_money_screen.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  bool _isProcessing = false;
  final TextEditingController _textEditingController = TextEditingController();

  void _handleScannedCode(String code) {
    if (code.contains('@')) {
      setState(() {
        _isProcessing = true;
      });
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SendMoneyScreen(initialEmail: code),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use a platform check to show the appropriate UI
    final isDesktop = const LocalPlatform().isMacOS || const LocalPlatform().isWindows || const LocalPlatform().isLinux;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan QR Code'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: isDesktop ? _buildDesktopScanner() : _buildMobileScanner(),
    );
  }

  Widget _buildMobileScanner() {
    return Stack(
      children: [
        MobileScanner(
          onDetect: (capture) {
            if (_isProcessing) return;
            final List<Barcode> barcodes = capture.barcodes;
            if (barcodes.isNotEmpty) {
              final String? code = barcodes.first.rawValue;
              if (code != null) {
                _handleScannedCode(code);
              }
            }
          },
        ),
        Center(
          child: Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.green, width: 4),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDesktopScanner() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'QR scanning is not available on desktop. \nPlease enter the recipient\'s email manually.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _textEditingController,
            decoration: const InputDecoration(
              labelText: 'Recipient Email',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              if (_textEditingController.text.isNotEmpty) {
                _handleScannedCode(_textEditingController.text);
              }
            },
            child: const Text('Proceed'),
          ),
        ],
      ),
    );
  }
}
