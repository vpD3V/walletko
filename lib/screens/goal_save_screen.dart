import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class GoalSaveScreen extends StatefulWidget {
  const GoalSaveScreen({super.key});

  @override
  State<GoalSaveScreen> createState() => _GoalSaveScreenState();
}

class _GoalSaveScreenState extends State<GoalSaveScreen> {
  final _goalNameController = TextEditingController();
  final _targetAmountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _goalNameController.dispose();
    _targetAmountController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    // This is a dummy refresh. The StreamBuilder will automatically update with new data.
    await Future.delayed(const Duration(seconds: 1));
    setState(() {});
  }

  Future<void> _createGoal() async {
    if (!_formKey.currentState!.validate()) return;

    final goalName = _goalNameController.text;
    final targetAmount = double.parse(_targetAmountController.text);
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) return;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUser.uid)
        .collection('goals')
        .add({
      'name': goalName,
      'targetAmount': targetAmount,
      'currentAmount': 0.0,
      'createdAt': FieldValue.serverTimestamp(),
    });

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _depositToGoal(DocumentReference goalRef, double currentGoalAmount) async {
    final amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Deposit to Goal'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: amountController,
            decoration: const InputDecoration(labelText: 'Amount'),
            keyboardType: TextInputType.number,
            validator: (value) => value!.isEmpty ? 'Enter an amount' : null,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final depositAmount = double.parse(amountController.text);
                final userDocRef = FirebaseFirestore.instance.collection('users').doc(currentUser.uid);

                await FirebaseFirestore.instance.runTransaction((transaction) async {
                  final userSnapshot = await transaction.get(userDocRef);
                  final userBalance = (userSnapshot.data()!['balance'] ?? 0.0);

                  if (userBalance < depositAmount) {
                    throw Exception('Insufficient balance');
                  }

                  transaction.update(userDocRef, {'balance': userBalance - depositAmount});
                  transaction.update(goalRef, {'currentAmount': currentGoalAmount + depositAmount});
                });

                if (mounted) {
                  Navigator.of( context).pop();
                }
              }
            },
            child: const Text('Deposit'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteGoal(DocumentReference goalRef, double currentGoalAmount) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final userDocRef = FirebaseFirestore.instance.collection('users').doc(currentUser.uid);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final userSnapshot = await transaction.get(userDocRef);
      final userBalance = (userSnapshot.data()!['balance'] ?? 0.0);

      // Return the saved amount to the main balance
      transaction.update(userDocRef, {'balance': userBalance + currentGoalAmount});
      transaction.delete(goalRef);
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final NumberFormat currencyFormatter = NumberFormat('#,##0.00', 'en_US');

    return Scaffold(
      appBar: AppBar(
        title: const Text('GoalSave'),
      ),
      body: currentUser == null
          ? const Center(child: Text("Please log in."))
          : RefreshIndicator(
              onRefresh: _refreshData,
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(currentUser.uid)
                    .collection('goals')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                  return ListView.builder(
                    itemCount: snapshot.data!.docs.length,
                    itemBuilder: (context, index) {
                      final goal = snapshot.data!.docs[index];
                      final currentAmount = (goal['currentAmount'] as num).toDouble();
                      final targetAmount = (goal['targetAmount'] as num).toDouble();
                      final progress = targetAmount > 0 ? currentAmount / targetAmount : 0.0;

                      return Dismissible(
                        key: Key(goal.id),
                        direction: DismissDirection.endToStart,
                        onDismissed: (direction) {
                          _deleteGoal(goal.reference, currentAmount);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${goal['name']} deleted and funds returned.')),
                          );
                        },
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: Card(
                          margin: const EdgeInsets.all(8.0),
                          child: ListTile(
                            title: Text(goal['name']),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text('₱${currencyFormatter.format(currentAmount)} / ₱${currencyFormatter.format(targetAmount)}'),
                                const SizedBox(height: 4),
                                LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor: Colors.grey[300],
                                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                                ),
                              ],
                            ),
                            onTap: () => _depositToGoal(goal.reference, currentAmount),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('New Goal'),
              content: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: _goalNameController,
                      decoration: const InputDecoration(labelText: 'Goal Name'),
                      validator: (value) => value!.isEmpty ? 'Enter a name' : null,
                    ),
                    TextFormField(
                      controller: _targetAmountController,
                      decoration: const InputDecoration(labelText: 'Target Amount'),
                      keyboardType: TextInputType.number,
                      validator: (value) => value!.isEmpty ? 'Enter an amount' : null,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                ElevatedButton(onPressed: _createGoal, child: const Text('Create')),
              ],
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
