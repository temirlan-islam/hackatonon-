import '../models/transaction.dart';
import 'package:collection/collection.dart';

class FinancialAnalyzer {
  List<String> generateRecommendations(
    List<Transaction> transactions,
    double monthlyIncome,
    double monthlyExpenses,
    double subscriptionCost,
  ) {
    final recommendations = <String>[];
    
    final categorySpending = transactions
        .where((t) => t.type == TransactionType.expense)
        .groupListsBy((t) => t.category)
        .map((key, value) => MapEntry(key, value.fold<double>(0, (sum, t) => sum + t.amount)));
    
    final totalSpending = categorySpending.values.fold<double>(0, (sum, amount) => sum + amount);
    
    // High spending warning
    if (monthlyExpenses > monthlyIncome * 0.9) {
      recommendations.add('⚠️ Ваши расходы составляют более 90% от дохода. Рекомендуется сократить траты.');
    }
    
    // Category analysis
    if (categorySpending.isNotEmpty) {
      final maxCategory = categorySpending.entries.reduce((a, b) => a.value > b.value ? a : b);
      if (maxCategory.value > totalSpending * 0.3) {
        recommendations.add('💡 Больше всего вы тратите на категорию "${maxCategory.key}" (${maxCategory.value.toStringAsFixed(2)} ₸). Рассмотрите возможность оптимизации.');
      }
    }
    
    // Subscription analysis
    if (subscriptionCost > monthlyIncome * 0.15) {
      recommendations.add('📱 Подписки составляют более 15% от дохода. Проверьте, все ли подписки вам действительно нужны.');
    }
    
    // Savings recommendation
    final savingsRate = monthlyIncome > 0 ? (monthlyIncome - monthlyExpenses) / monthlyIncome : 0;
    if (savingsRate < 0.1 && savingsRate > 0) {
      recommendations.add('💰 Рекомендуется откладывать минимум 10% от дохода. Сейчас вы откладываете ${(savingsRate * 100).toStringAsFixed(1)}%.');
    } else if (savingsRate < 0) {
      recommendations.add('🚨 Вы тратите больше, чем зарабатываете! Необходимо срочно пересмотреть бюджет.');
    }
    
    // Small expenses
    final smallExpenses = transactions
        .where((t) => t.type == TransactionType.expense && t.amount < 50)
        .fold<double>(0, (sum, t) => sum + t.amount);
    
    if (smallExpenses > monthlyIncome * 0.2) {
      recommendations.add('☕ Мелкие расходы (менее 50 ₸) составляют значительную часть бюджета. Отслеживайте их внимательнее.');
    }
    
    return recommendations.isEmpty
        ? ['✅ Ваши финансы выглядят хорошо! Продолжайте в том же духе.']
        : recommendations;
  }

  Map<String, double> forecastExpenses(List<Transaction> transactions, {int months = 3}) {
    final forecast = <String, double>{};
    
    final monthlyAverages = <String, List<double>>{};
    
    transactions
        .where((t) => t.type == TransactionType.expense)
        .forEach((transaction) {
      final monthKey = '${transaction.date.year}-${transaction.date.month}';
      monthlyAverages.putIfAbsent(transaction.category, () => []).add(transaction.amount);
    });
    
    monthlyAverages.forEach((category, amounts) {
      final average = amounts.reduce((a, b) => a + b) / amounts.length;
      forecast[category] = average * months;
    });
    
    return forecast;
  }

  String analyzeSpendingTrend(List<Transaction> transactions) {
    if (transactions.length < 2) {
      return 'Недостаточно данных для анализа тренда';
    }
    
    final sortedTransactions = transactions
        .where((t) => t.type == TransactionType.expense)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    
    if (sortedTransactions.length < 2) {
      return 'Недостаточно данных для анализа тренда';
    }
    
    final mid = sortedTransactions.length ~/ 2;
    final firstHalf = sortedTransactions.sublist(0, mid);
    final secondHalf = sortedTransactions.sublist(mid);
    
    final firstHalfTotal = firstHalf.fold<double>(0, (sum, t) => sum + t.amount);
    final secondHalfTotal = secondHalf.fold<double>(0, (sum, t) => sum + t.amount);
    
    if (firstHalfTotal == 0) {
      return 'Недостаточно данных для анализа тренда';
    }
    
    final change = ((secondHalfTotal - firstHalfTotal) / firstHalfTotal) * 100;
    
    if (change > 10) {
      return '📈 Расходы увеличились на ${change.toStringAsFixed(1)}%';
    } else if (change < -10) {
      return '📉 Расходы уменьшились на ${change.abs().toStringAsFixed(1)}%';
    } else {
      return '➡️ Расходы остаются стабильными (изменение ${change.toStringAsFixed(1)}%)';
    }
  }
}

