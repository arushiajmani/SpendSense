import '../models/transaction.dart';

class TransactionService {
  static final TransactionService _instance = TransactionService._internal();
  factory TransactionService() => _instance;
  TransactionService._internal();

  List<Transaction> _transactions = [];

  // Initialize with mock data (later replace with DB)
  void init(List<Transaction> mockTransactions) {
    _transactions = List.from(mockTransactions);
  }

  List<Transaction> get transactions => List.unmodifiable(_transactions);

  void addTransaction(Transaction txn) {
    _transactions.add(txn);
    // TODO: save to local DB
  }

  void addMultipleTransactions(List<Transaction> txns) {
    _transactions.addAll(txns);
  }

  void clearUserAdded() {
    // Keep only mock ones (if needed)
  }
}