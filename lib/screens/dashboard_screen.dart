import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:walletko/screens/cash_in_screen.dart';
import 'package:walletko/screens/credit_screen.dart';
import 'package:walletko/screens/goal_save_screen.dart';
import 'package:walletko/screens/load_screen.dart';
import 'package:walletko/screens/pay_bills_screen.dart';
import 'package:walletko/screens/request_money_screen.dart';
import 'package:walletko/screens/send_money_screen.dart';
import 'package:walletko/screens/split_bill_screen.dart';
import 'package:walletko/screens/transfer_screen.dart';
import 'package:walletko/screens/walletko_card_screen.dart';
import 'package:walletko/screens/walletko_mall_screen.dart';
import 'package:walletko/utils/custom_page_route.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  Stream<DocumentSnapshot>? _userStream;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    if (_currentUser != null) {
      _userStream = FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser.uid)
          .snapshots();
    }

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    // This is a dummy refresh. The StreamBuilder will automatically update with new data.
    // In a real app, you might re-fetch data from an API here.
    await Future.delayed(const Duration(seconds: 1));
    setState(() {}); // This will trigger a rebuild of the StreamBuilder
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: _currentUser == null
          ? const Center(child: Text('Not logged in.'))
          : SafeArea(child: _buildDashboardBody()),
    );
  }

  Widget _buildDashboardBody() {
    final NumberFormat currencyFormatter = NumberFormat('#,##0.00', 'en_US');

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: StreamBuilder<DocumentSnapshot>(
        stream: _userStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Could not load user data.'));
          }

          final userData = snapshot.data!.data() as Map<String, dynamic>;
          final balance = userData['balance'] ?? 0.00;
          final isVerified = userData['verificationStatus'] == 'Fully Verified';

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(), // Ensure scrolling is always enabled for RefreshIndicator
            padding: const EdgeInsets.all(16.0),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Balance Card
                    Card(
                      elevation: 2.0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Balance',
                              style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      '₱ ${currencyFormatter.format(balance)}',
                                      style: const TextStyle(
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(context, FadePageRoute(child: const CashInScreen()));
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  child: const Text('Cash In'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Action Buttons Grid
                    GridView.count(
                      crossAxisCount: 4,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      children: [
                        _buildActionButton(Icons.send_outlined, 'Send', isVerified ? () {
                           Navigator.push(context, FadePageRoute(child: const SendMoneyScreen()));
                        } : null),
                        _buildActionButton(Icons.arrow_downward, 'Request', isVerified ? () {
                           Navigator.push(context, FadePageRoute(child: const RequestMoneyScreen()));
                        } : null),
                        _buildActionButton(Icons.phone_android_outlined, 'Load', () {
                           Navigator.push(context, FadePageRoute(child: const LoadScreen()));
                        }),
                        _buildActionButton(Icons.receipt_long_outlined, 'Bills', () {
                           Navigator.push(context, FadePageRoute(child: const PayBillsScreen()));
                        }),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // New Features Section
                    _buildSectionTitle('More Features'),
                    _buildFeatureRow(Icons.swap_horiz, 'Bank Transfer', isVerified ? () {
                      Navigator.push(context, FadePageRoute(child: const TransferScreen()));
                    } : null),
                    _buildFeatureRow(Icons.savings_outlined, 'GoalSave', () {
                      Navigator.push(context, FadePageRoute(child: const GoalSaveScreen()));
                    }),
                    _buildFeatureRow(Icons.call_split_outlined, 'Split Bill', () {
                      Navigator.push(context, FadePageRoute(child: const SplitBillScreen()));
                    }),
                    _buildFeatureRow(Icons.credit_card, 'WalletKo Card', isVerified ? () {
                      Navigator.push(context, FadePageRoute(child: const WalletKoCardScreen()));
                    } : null),
                    _buildFeatureRow(Icons.monetization_on, 'Credit & Loans', isVerified ? () {
                      Navigator.push(context, FadePageRoute(child: const CreditScreen()));
                    } : null),
                    _buildFeatureRow(Icons.store, 'WalletKo Mall', () {
                      Navigator.push(context, FadePageRoute(child: const WalletKoMallScreen()));
                    }),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, [VoidCallback? onTap]) {
    return _ActionButton(
      icon: icon,
      label: label,
      onTap: onTap,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String title, [VoidCallback? onTap]) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: Colors.green),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap ?? () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Verify your account to use this feature.')),
          );
        },
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ActionButton({required this.icon, required this.label, this.onTap});

  @override
  __ActionButtonState createState() => __ActionButtonState();
}

class __ActionButtonState extends State<_ActionButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: Card(
          elevation: 1.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: widget.onTap != null ? Colors.green : Colors.grey, size: 32),
              const SizedBox(height: 8),
              Text(widget.label, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
