import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import '../providers/transaction_provider.dart';
import '../providers/subscription_provider.dart';
import '../providers/user_profile_provider.dart';
import '../utils/financial_analyzer.dart';
import '../utils/ai_service.dart';
import '../models/transaction.dart';

class AIAssistantScreen extends StatefulWidget {
  final String language;
  
  const AIAssistantScreen({super.key, this.language = 'ru'});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  final AIService _aiService = AIService();
  final FinancialAnalyzer _analyzer = FinancialAnalyzer();
  bool _isLoading = false;
  List<String> _recommendations = [];
  Map<String, double> _forecast = {};
  String _spendingTrend = '';
  bool _hasUserMessage = false; // Флаг для отслеживания первого сообщения

  @override
  void initState() {
    super.initState();
    _loadAnalysis();
  }

  Future<void> _loadAnalysis() async {
    final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
    final subscriptionProvider = Provider.of<SubscriptionProvider>(context, listen: false);

    final transactions = transactionProvider.transactions;
    final monthlyIncome = await transactionProvider.getMonthlyIncome();
    final monthlyExpenses = await transactionProvider.getMonthlyExpenses();
    final subscriptionCost = await subscriptionProvider.getTotalMonthlyCost();

    setState(() {
      _recommendations = _analyzer.generateRecommendations(
        transactions,
        monthlyIncome,
        monthlyExpenses,
        subscriptionCost,
      );
      _forecast = _analyzer.forecastExpenses(transactions);
      _spendingTrend = _analyzer.analyzeSpendingTrend(transactions);
    });
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    final userMessage = _messageController.text.trim();
    _messageController.clear();

    setState(() {
      _messages.add(ChatMessage(text: userMessage, isUser: true));
      _isLoading = true;
      _hasUserMessage = true; // Скрываем карточки после первого сообщения
    });

    final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
    final subscriptionProvider = Provider.of<SubscriptionProvider>(context, listen: false);

    final transactions = transactionProvider.transactions;
    final subscriptions = subscriptionProvider.subscriptions;
    final monthlyIncome = await transactionProvider.getMonthlyIncome();
    final monthlyExpenses = await transactionProvider.getMonthlyExpenses();
    final subscriptionCost = await subscriptionProvider.getTotalMonthlyCost();

    // Сначала проверяем локальные ответы для простых вопросов
    String? localResponse = _generateLocalResponse(
      userMessage, 
      transactions, 
      subscriptions,
      monthlyIncome, 
      monthlyExpenses, 
      subscriptionCost
    );

    String response;
    
    // Если есть локальный ответ (не общий), используем его
    if (localResponse != null && !localResponse.contains('Я могу помочь') && !localResponse.contains('I can help')) {
      response = localResponse;
    } else {
      // Для всех остальных вопросов используем AI
      final subscriptionsList = subscriptions.map((s) => 
        '${s.name}: ${s.monthlyCost.toStringAsFixed(2)} ₸/месяц'
      ).join('\n');
      
      // Собираем категории расходов
      final categoryExpenses = <String, double>{};
      for (var t in transactions.where((t) => t.type == TransactionType.expense)) {
        categoryExpenses[t.category] = (categoryExpenses[t.category] ?? 0) + t.amount;
      }
      final categoryList = categoryExpenses.entries.map((e) => 
        '${e.key}: ${e.value.toStringAsFixed(2)} ₸'
      ).join('\n');
      
      final context = '''
        Финансовая информация пользователя:
        
        Ежемесячный доход: ${monthlyIncome.toStringAsFixed(2)} ₸
        Ежемесячные расходы: ${monthlyExpenses.toStringAsFixed(2)} ₸
        Баланс: ${(monthlyIncome - monthlyExpenses).toStringAsFixed(2)} ₸
        Общая стоимость подписок: ${subscriptionCost.toStringAsFixed(2)} ₸/месяц
        Количество транзакций: ${transactions.length}
        
        Список подписок:
        ${subscriptionsList.isNotEmpty ? subscriptionsList : 'Нет подписок'}
        
        Расходы по категориям:
        ${categoryList.isNotEmpty ? categoryList : 'Нет данных'}
        
        Рекомендации:
        ${_recommendations.isNotEmpty ? _recommendations.join('\n') : 'Нет рекомендаций'}
        
        Тренд расходов: $_spendingTrend
      ''';
      
      try {
        response = await _aiService.getResponse(userMessage, context, language: widget.language);
      } catch (e) {
        // Если AI не работает, используем локальный ответ
        response = localResponse ?? (widget.language == 'ru' 
            ? 'Извините, произошла ошибка. Попробуйте еще раз.'
            : 'Sorry, an error occurred. Please try again.');
      }
    }

    setState(() {
      _messages.add(ChatMessage(text: response, isUser: false));
      _isLoading = false;
    });
  }

  String? _generateLocalResponse(
    String message,
    List transactions,
    List subscriptions,
    double monthlyIncome,
    double monthlyExpenses,
    double subscriptionCost,
  ) {
    final msg = message.toLowerCase();
    final isRu = widget.language == 'ru';

    // Приветствие
    if (msg.contains('привет') || msg.contains('hello') || msg.contains('здравствуй') || msg.contains('hi')) {
      return isRu 
          ? 'Привет! Я ваш финансовый ассистент. Готов помочь вам с любыми вопросами о ваших финансах, бюджете или финансовом планировании. Что вас интересует?'
          : 'Hello! I am your financial assistant. Ready to help you with any questions about your finances, budget, or financial planning. What are you interested in?';
    }

    if (msg.contains('баланс') || msg.contains('balance')) {
      final balance = monthlyIncome - monthlyExpenses;
      return isRu
          ? 'Ваш текущий баланс: ${balance.toStringAsFixed(2)} ₸\n\nРекомендации:\n${_recommendations.join('\n\n')}'
          : 'Your current balance: ${balance.toStringAsFixed(2)} ₸\n\nRecommendations:\n${_recommendations.join('\n\n')}';
    }

    // Вопросы о подписках
    if (msg.contains('подписк') || msg.contains('subscription')) {
      if (subscriptions.isEmpty) {
        return isRu 
            ? 'У вас пока нет подписок.'
            : 'You don\'t have any subscriptions yet.';
      }

      // Самая дорогая подписка
      if (msg.contains('дорог') || msg.contains('сам') || msg.contains('expensive') || msg.contains('most')) {
        subscriptions.sort((a, b) => b.monthlyCost.compareTo(a.monthlyCost));
        final mostExpensive = subscriptions.first;
        return isRu
            ? 'Самая дорогая подписка: ${mostExpensive.name} - ${mostExpensive.monthlyCost.toStringAsFixed(2)} ₸/месяц'
            : 'Most expensive subscription: ${mostExpensive.name} - ${mostExpensive.monthlyCost.toStringAsFixed(2)} ₸/month';
      }

      // Какие подписки не продлевать
      if (msg.contains('не продлевать') || msg.contains('отменить') || msg.contains('отказаться') || 
          msg.contains('cancel') || msg.contains('don\'t renew') || msg.contains('remove')) {
        if (subscriptions.isEmpty) {
          return isRu 
              ? 'У вас нет подписок для анализа.'
              : 'You don\'t have any subscriptions to analyze.';
        }
        
        // Сортируем по стоимости
        final sortedSubs = List.from(subscriptions)..sort((a, b) => b.monthlyCost.compareTo(a.monthlyCost));
        final expensiveSubs = sortedSubs.take(2).map((s) => 
          '• ${s.name}: ${s.monthlyCost.toStringAsFixed(2)} ₸/месяц'
        ).join('\n');
        
        return isRu
            ? 'Рекомендую рассмотреть возможность отмены следующих подписок:\n\n$expensiveSubs\n\nЭти подписки самые дорогие. Оцените, действительно ли вы используете их регулярно.'
            : 'I recommend considering canceling the following subscriptions:\n\n$expensiveSubs\n\nThese are the most expensive subscriptions. Evaluate if you really use them regularly.';
      }

      // Список всех подписок
      if (msg.contains('список') || msg.contains('все') || msg.contains('list') || msg.contains('all')) {
        final subsList = subscriptions.map((s) => 
          '• ${s.name}: ${s.monthlyCost.toStringAsFixed(2)} ₸/месяц'
        ).join('\n');
        return isRu
            ? 'Ваши подписки:\n\n$subsList\n\nОбщая стоимость: ${subscriptionCost.toStringAsFixed(2)} ₸/месяц'
            : 'Your subscriptions:\n\n$subsList\n\nTotal cost: ${subscriptionCost.toStringAsFixed(2)} ₸/month';
      }

      // Общая стоимость
      return isRu
          ? 'Общая стоимость ваших подписок составляет ${subscriptionCost.toStringAsFixed(2)} ₸ в месяц.\n\nУ вас ${subscriptions.length} ${subscriptions.length == 1 ? 'подписка' : subscriptions.length < 5 ? 'подписки' : 'подписок'}.'
          : 'Total cost of your subscriptions is ${subscriptionCost.toStringAsFixed(2)} ₸ per month.\n\nYou have ${subscriptions.length} subscription${subscriptions.length == 1 ? '' : 's'}.';
    }

    if (msg.contains('прогноз') || msg.contains('forecast')) {
      if (_forecast.isEmpty) {
        return isRu 
            ? 'Недостаточно данных для прогноза.'
            : 'Not enough data for a forecast.';
      }
      return isRu
          ? 'Прогноз расходов на 3 месяца:\n\n' +
              _forecast.entries.map((e) => '${e.key}: ${e.value.toStringAsFixed(2)} ₸').join('\n')
          : '3-Month Expense Forecast:\n\n' +
              _forecast.entries.map((e) => '${e.key}: ${e.value.toStringAsFixed(2)} ₸').join('\n');
    }

    if (msg.contains('рекомендац') || msg.contains('recommend')) {
      if (_recommendations.isEmpty) {
        return isRu 
            ? 'Пока нет рекомендаций. Добавьте транзакции для анализа.'
            : 'No recommendations yet. Add transactions for analysis.';
      }
      return _recommendations.join('\n\n');
    }

    if (msg.contains('тренд') || msg.contains('trend')) {
      return _spendingTrend;
    }

    if (msg.contains('доход') || msg.contains('income')) {
      return isRu
          ? 'Ваш ежемесячный доход: ${monthlyIncome.toStringAsFixed(2)} ₸'
          : 'Your monthly income: ${monthlyIncome.toStringAsFixed(2)} ₸';
    }

    if (msg.contains('расход') || msg.contains('expense')) {
      return isRu
          ? 'Ваши ежемесячные расходы: ${monthlyExpenses.toStringAsFixed(2)} ₸'
          : 'Your monthly expenses: ${monthlyExpenses.toStringAsFixed(2)} ₸';
    }

    // Возвращаем null для общих вопросов, чтобы AI мог ответить
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Assistant'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAnalysis,
          ),
        ],
      ),
      body: Column(
        children: [
          // Показываем карточки только до первого сообщения пользователя
          if (_recommendations.isNotEmpty && !_hasUserMessage)
            _buildRecommendationsCard(),
          if (_forecast.isNotEmpty && !_hasUserMessage)
            _buildForecastCard(),
          Expanded(
            child: _messages.isEmpty
                ? const Center(child: Text('Ask a question about your finances'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == _messages.length) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return _ChatBubble(
                        message: _messages[index],
                        language: widget.language,
                      );
                    },
                  ),
          ),
          _buildInputField(),
        ],
      ),
    );
  }

  Widget _buildRecommendationsCard() {
    return Card(
      margin: const EdgeInsets.all(16),
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recommendations',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            ..._recommendations.map((rec) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(rec),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildForecastCard() {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '3-Month Forecast',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            ..._forecast.entries.map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(e.key),
                      Text(
                        e.value.toStringAsFixed(2),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                hintText: 'Ask a question...',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _isLoading ? null : _sendMessage,
          ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;

  ChatMessage({required this.text, required this.isUser});
}

class _ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final String language;

  const _ChatBubble({
    required this.message,
    required this.language,
  });

  Widget _buildAvatar(BuildContext context, bool isUser) {
    if (isUser) {
      // Аватарка пользователя
      return Consumer<UserProfileProvider>(
        builder: (context, profileProvider, child) {
          final profileImage = profileProvider.profileImageBase64;
          
          return Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF6C5CE7),
                width: 2,
              ),
              image: profileImage != null
                  ? DecorationImage(
                      image: MemoryImage(
                        base64Decode(profileImage),
                      ),
                      fit: BoxFit.cover,
                    )
                  : null,
              color: profileImage == null
                  ? const Color(0xFF6C5CE7).withOpacity(0.1)
                  : null,
            ),
            child: profileImage == null
                ? const Icon(
                    Icons.person_rounded,
                    color: Color(0xFF6C5CE7),
                    size: 24,
                  )
                : null,
          );
        },
      );
    } else {
      // Аватарка AI
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6C5CE7).withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Icon(
          Icons.smart_toy_rounded,
          color: Colors.white,
          size: 24,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Row(
        mainAxisAlignment: message.isUser 
            ? MainAxisAlignment.end 
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!message.isUser) ...[
            _buildAvatar(context, false),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: message.isUser
                    ? const Color(0xFF6C5CE7)
                    : Colors.grey[200],
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(message.isUser ? 16 : 4),
                  bottomRight: Radius.circular(message.isUser ? 4 : 16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  color: message.isUser
                      ? Colors.white
                      : Colors.black87,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            _buildAvatar(context, true),
          ],
        ],
      ),
    );
  }
}

