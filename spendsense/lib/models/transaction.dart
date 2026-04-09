import 'package:flutter/material.dart';
import 'categories.dart';

class Transaction {
  final String id;
  final double amount;
  final String merchant;
  final DateTime timestamp;
  final String rawDescription;
  final SpendingCategory category;
  final double confidence;
  final double anomalyScore;
  final bool isImpulse;

  Transaction({
    required this.id,
    required this.amount,
    required this.merchant,
    required this.timestamp,
    required this.rawDescription,
    required this.category,
    required this.confidence,
    required this.anomalyScore,
    required this.isImpulse,
  });

  factory Transaction.fromMockJson(Map<String, dynamic> json) {
    // Map string category to enum
    final catStr = json['ml_category'] as String;
    SpendingCategory cat;
    switch (catStr) {
      case 'FOOD':
        cat = SpendingCategory.food;
        break;
      case 'SHOPPING':
        cat = SpendingCategory.shopping;
        break;
      case 'TRANSPORT':
        cat = SpendingCategory.transport;
        break;
      case 'ENTERTAINMENT':
        cat = SpendingCategory.entertainment;
        break;
      default:
        cat = SpendingCategory.other;
    }
    return Transaction(
      id: json['id'],
      amount: json['amount'].toDouble(),
      merchant: json['merchant'],
      timestamp: DateTime.parse(json['timestamp']),
      rawDescription: json['raw_description'],
      category: cat,
      confidence: json['confidence'].toDouble(),
      anomalyScore: json['anomaly_score'].toDouble(),
      isImpulse: json['is_impulse'],
    );
  }

  String get formattedAmount => '₹${amount.toStringAsFixed(0)}';
  String get formattedTime => '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
  String get formattedDate => '${timestamp.day}/${timestamp.month}';
}