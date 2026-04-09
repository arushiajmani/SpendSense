import 'package:flutter/material.dart';
import '../services/mock_ml_service.dart';
import '../models/transaction.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final MockMLService _mlService = MockMLService();
  List<Transaction> _transactions = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final txn = await _mlService.getTransactions();
    setState(() {
      _transactions = txn;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction History')),
      body: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _transactions.length,
        itemBuilder: (ctx, i) {
          final t = _transactions[i];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: t.isImpulse ? Colors.red.shade100 : Colors.grey.shade200,
                child: Icon(t.category.icon, color: t.isImpulse ? Colors.red : Colors.grey),
              ),
              title: Text(t.merchant),
              subtitle: Text('${t.category.displayName} • ${t.formattedDate}'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(t.formattedAmount, style: const TextStyle(fontWeight: FontWeight.bold)),
                  if (t.isImpulse)
                    const Icon(Icons.warning_amber, size: 16, color: Colors.orange),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}