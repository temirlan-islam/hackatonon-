class Subscription {
  final int? id;
  final String name;
  final double monthlyCost;
  final DateTime nextPaymentDate;
  final String category;

  Subscription({
    this.id,
    required this.name,
    required this.monthlyCost,
    required this.nextPaymentDate,
    this.category = 'Other',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'monthlyCost': monthlyCost,
      'nextPaymentDate': nextPaymentDate.millisecondsSinceEpoch,
      'category': category,
    };
  }

  factory Subscription.fromMap(Map<String, dynamic> map) {
    return Subscription(
      id: map['id'] as int?,
      name: map['name'] as String,
      monthlyCost: map['monthlyCost'] as double,
      nextPaymentDate:
          DateTime.fromMillisecondsSinceEpoch(map['nextPaymentDate'] as int),
      category: map['category'] as String? ?? 'Other',
    );
  }
}


