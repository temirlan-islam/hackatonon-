class Category {
  static const String food = 'Еда';
  static const String transport = 'Транспорт';
  static const String shopping = 'Покупки';
  static const String entertainment = 'Развлечения';
  static const String bills = 'Счета';
  static const String health = 'Здоровье';
  static const String other = 'Другое';
  static const String income = 'Доход';

  static List<String> get allCategories => [
        food,
        transport,
        shopping,
        entertainment,
        bills,
        health,
        other,
      ];
  
  static String getCategoryName(String category, {String language = 'ru'}) {
    if (language == 'en') {
      final translations = {
        'Еда': 'Food',
        'Транспорт': 'Transport',
        'Покупки': 'Shopping',
        'Развлечения': 'Entertainment',
        'Счета': 'Bills',
        'Здоровье': 'Health',
        'Другое': 'Other',
        'Доход': 'Income',
      };
      return translations[category] ?? category;
    }
    return category;
  }

  static String categorizeTransaction(String description, double amount) {
    final desc = description.toLowerCase();
    
    if (desc.contains('food') || desc.contains('restaurant') || 
        desc.contains('cafe') || desc.contains('grocery') ||
        desc.contains('supermarket') || desc.contains('пища') ||
        desc.contains('ресторан') || desc.contains('кафе') ||
        desc.contains('продукты')) {
      return food;
    }
    
    if (desc.contains('taxi') || desc.contains('uber') ||
        desc.contains('metro') || desc.contains('bus') ||
        desc.contains('train') || desc.contains('transport') ||
        desc.contains('транспорт') || desc.contains('такси') ||
        desc.contains('метро')) {
      return transport;
    }
    
    if (desc.contains('shop') || desc.contains('store') ||
        desc.contains('amazon') || desc.contains('магазин') ||
        desc.contains('покупка')) {
      return shopping;
    }
    
    if (desc.contains('cinema') || desc.contains('movie') ||
        desc.contains('netflix') || desc.contains('spotify') ||
        desc.contains('entertainment') || desc.contains('кино') ||
        desc.contains('развлечение')) {
      return entertainment;
    }
    
    if (desc.contains('bill') || desc.contains('utility') ||
        desc.contains('electricity') || desc.contains('water') ||
        desc.contains('internet') || desc.contains('phone') ||
        desc.contains('счет') || desc.contains('коммунальные')) {
      return bills;
    }
    
    if (desc.contains('pharmacy') || desc.contains('doctor') ||
        desc.contains('hospital') || desc.contains('medicine') ||
        desc.contains('health') || desc.contains('аптека') ||
        desc.contains('врач') || desc.contains('здоровье')) {
      return health;
    }
    
    return other;
  }
}

