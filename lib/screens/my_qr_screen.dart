import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class MyQrScreen extends StatelessWidget {
  const MyQrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userEmail = user?.email;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My QR Code'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (userEmail != null)
              QrImageView(
                data: userEmail,
                version: QrVersions.auto,
                size: 250.0,
                embeddedImage: const AssetImage('assets/icon/icon.png'), // Optional: Add your app icon
                embeddedImageStyle: const QrEmbeddedImageStyle(
                  size: Size(40, 40),
                ),
              )
            else
              const Text('Could not generate QR code. User not logged in.'),
            const SizedBox(height: 24),
            Text(
              'Scan this QR code to receive money.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (userEmail != null)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  userEmail,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
