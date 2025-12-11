import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen({super.key});

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> with SingleTickerProviderStateMixin {
  final _currentUser = FirebaseAuth.instance.currentUser;
  late AnimationController _animationController;
  int _requestCount = 0;
  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    await Future.delayed(const Duration(seconds: 1));
    setState(() {});
  }

  Future<void> _handleRequest(DocumentSnapshot request, bool approve) async {
    final requestRef = request.reference;
    final requestData = request.data() as Map<String, dynamic>;

    if (approve) {
      final amount = requestData['amount'] as double;
      final requesterId = requestData['requesterId'];
      final requesterEmail = requestData['requesterEmail'] ?? 'a user';
      
      final senderRef = FirebaseFirestore.instance.collection('users').doc(_currentUser!.uid);
      final receiverRef = FirebaseFirestore.instance.collection('users').doc(requesterId);

      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final senderSnapshot = await transaction.get(senderRef);
        final senderData = senderSnapshot.data() as Map<String, dynamic>;
        final newSenderBalance = (senderData['balance'] ?? 0.0) - amount;
        if (newSenderBalance < 0) throw Exception('Insufficient balance');

        final receiverSnapshot = await transaction.get(receiverRef);
        final newReceiverBalance = (receiverSnapshot.data()!['balance'] ?? 0.0) + amount;

        // Update balances
        transaction.update(senderRef, {'balance': newSenderBalance});
        transaction.update(receiverRef, {'balance': newReceiverBalance});

        // Create transaction record for the sender (the one approving)
        final senderTxRef = senderRef.collection('transactions').doc();
        transaction.set(senderTxRef, {
          'type': 'sent',
          'amount': amount,
          'details': 'Sent to $requesterEmail',
          'timestamp': FieldValue.serverTimestamp(),
        });

        // Create transaction record for the receiver (the one who requested)
        final receiverTxRef = receiverRef.collection('transactions').doc();
        transaction.set(receiverTxRef, {
          'type': 'received',
          'amount': amount,
          'details': 'Received from ${senderData['email'] ?? 'a user'}',
          'timestamp': FieldValue.serverTimestamp(),
        });

        // Update the request status
        transaction.update(requestRef, {'status': 'approved'});
      });
    } else {
      await requestRef.update({'status': 'declined'});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      backgroundColor: Colors.grey[100],
      body: _currentUser == null
          ? const Center(child: Text('Please log in.'))
          : RefreshIndicator(
              onRefresh: _refreshData,
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(_currentUser.uid)
                    .collection('payment_requests')
                    .where('status', isEqualTo: 'pending')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text('No pending requests.'));
                  }

                  // In-app notification logic
                  if (!_isFirstLoad && snapshot.data!.docs.length > _requestCount) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('You have a new payment request!')),
                      );
                    });
                  }
                  _requestCount = snapshot.data!.docs.length;
                  _isFirstLoad = false;

                  return ListView.builder(
                    padding: const EdgeInsets.all(8.0),
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      final request = snapshot.data!.docs[index];
                      final amount = request['amount'] as double;
                      final requesterName = request['requesterName'];

                      return FadeTransition(
                        opacity: _animationController,
                        child: SlideTransition(
                          position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
                            CurvedAnimation(
                              parent: _animationController,
                              curve: Interval(
                                (index / snapshot.data!.docs.length),
                                1.0,
                                curve: Curves.easeOut,
                              ),
                            ),
                          ),
                          child: Card(
                            elevation: 1.0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            margin: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Payment Request from $requesterName',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Amount: ₱${NumberFormat('#,##0.00').format(amount)}',
                                    style: const TextStyle(fontSize: 18),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton(
                                        onPressed: () => _handleRequest(request, false),
                                        child: const Text('Decline', style: TextStyle(color: Colors.red)),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        onPressed: () => _handleRequest(request, true),
                                        child: const Text('Approve'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
    );
  }
}
