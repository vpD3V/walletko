import 'package:flutter/material.dart';

class SplitBillScreen extends StatefulWidget {
  const SplitBillScreen({super.key});

  @override
  State<SplitBillScreen> createState() => _SplitBillScreenState();
}

class _SplitBillScreenState extends State<SplitBillScreen> {
  final _totalAmountController = TextEditingController();
  final _numberOfPeopleController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  double _amountPerPerson = 0.0;

  void _calculateSplit() {
    if (_formKey.currentState!.validate()) {
      final totalAmount = double.parse(_totalAmountController.text);
      final numberOfPeople = int.parse(_numberOfPeopleController.text);
      setState(() {
        _amountPerPerson = totalAmount / numberOfPeople;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Split Bill'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _totalAmountController,
                decoration: const InputDecoration(labelText: 'Total Bill Amount'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Enter total amount' : null,
              ),
              TextFormField(
                controller: _numberOfPeopleController,
                decoration: const InputDecoration(labelText: 'Number of People'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Enter number of people' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _calculateSplit,
                child: const Text('Calculate'),
              ),
              const SizedBox(height: 20),
              if (_amountPerPerson > 0)
                Text(
                  'Each person pays: ₱${_amountPerPerson.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
