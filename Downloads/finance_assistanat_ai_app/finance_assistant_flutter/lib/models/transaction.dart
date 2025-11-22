class Transaction {
  final int? id;
  final double amount;
  final String description;
  final String category;
  final DateTime date;
  final TransactionType type;

  Transaction({
    this.id,
    required this.amount,
    required this.description,
    required this.category,
    required this.date,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'description': description,
      'category': category,
      'date': date.millisecondsSinceEpoch,
      'type': type == TransactionType.income ? 'income' : 'expense',
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] as int?,
      amount: map['amount'] as double,
      description: map['description'] as String,
      category: map['category'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      type: map['type'] == 'income'
          ? TransactionType.income
          : TransactionType.expense,
    );
  }
}

enum TransactionType {
  income,
  expense,
}


