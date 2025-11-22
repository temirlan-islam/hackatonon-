import 'package:csv/csv.dart';
import 'dart:convert';
import '../models/transaction.dart';
import '../models/category.dart';
import 'package:intl/intl.dart';

class CSVParser {
  List<Transaction> parseBankStatement(String csvContent) {
    final transactions = <Transaction>[];
    final lines = const CsvToListConverter().convert(csvContent);
    
    // Skip header
    for (int i = 1; i < lines.length; i++) {
      final row = lines[i];
      if (row.length >= 3) {
        try {
          final dateStr = row[0].toString().trim();
          final description = row[1].toString().trim();
          final amountStr = row[2].toString().trim().replaceAll(',', '').replaceAll(' ', '');
          
          final amount = double.tryParse(amountStr);
          if (amount == null) continue;
          
          // Определяем тип транзакции по описанию
          final descLower = description.toLowerCase();
          final isIncome = descLower.contains('зарплата') || 
                          descLower.contains('доход') || 
                          descLower.contains('бонус') ||
                          descLower.contains('salary') ||
                          descLower.contains('income') ||
                          descLower.contains('bonus') ||
                          amount < 0; // Если отрицательное число - это расход
          
          final type = isIncome ? TransactionType.income : TransactionType.expense;
          final absoluteAmount = amount.abs();
          
          final date = _parseDate(dateStr);
          String category = Category.categorizeTransaction(description, absoluteAmount);
          
          // Если это доход, категория должна быть "Доход"
          if (type == TransactionType.income) {
            category = Category.income;
          }
          
          transactions.add(Transaction(
            amount: absoluteAmount,
            description: description,
            category: category,
            date: date,
            type: type,
          ));
        } catch (e) {
          continue;
        }
      }
    }
    
    return transactions;
  }

  DateTime _parseDate(String dateStr) {
    final formats = [
      'yyyy-MM-dd',
      'dd.MM.yyyy',
      'dd/MM/yyyy',
      'MM/dd/yyyy',
      'yyyy/MM/dd',
    ];
    
    for (var format in formats) {
      try {
        return DateFormat(format).parse(dateStr);
      } catch (e) {
        continue;
      }
    }
    
    return DateTime.now();
  }
}

