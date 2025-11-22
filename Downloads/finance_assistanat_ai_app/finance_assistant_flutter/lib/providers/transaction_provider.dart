import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import 'dart:io' show Platform;

class TransactionProvider with ChangeNotifier {
  List<Transaction> _transactions = [];
  bool _isLoading = false;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;

  TransactionProvider() {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();
    
    // Временно используем пустой список для всех платформ
    _transactions = [];
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTransaction(Transaction transaction) async {
    _transactions.add(transaction);
    notifyListeners();
  }

  Future<void> addTransactions(List<Transaction> transactions) async {
    _transactions.addAll(transactions);
    notifyListeners();
  }

  Future<void> deleteTransaction(int id) async {
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  Future<double> getMonthlyExpenses() async {
    // Считаем все расходы (для демо) или можно изменить на текущий месяц
    double total = 0.0;
    for (var t in _transactions) {
      if (t.type == TransactionType.expense) {
        total += t.amount;
      }
    }
    return total;
  }

  Future<double> getMonthlyIncome() async {
    // Считаем все доходы (для демо) или можно изменить на текущий месяц
    double total = 0.0;
    for (var t in _transactions) {
      if (t.type == TransactionType.income) {
        total += t.amount;
      }
    }
    return total;
  }
}
