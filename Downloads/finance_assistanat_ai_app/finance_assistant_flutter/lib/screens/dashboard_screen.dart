import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import '../providers/transaction_provider.dart';
import '../providers/subscription_provider.dart';
import '../providers/user_profile_provider.dart';
import '../utils/csv_parser.dart';
import '../models/subscription.dart';
import '../models/transaction.dart';

class DashboardScreen extends StatefulWidget {
  final String language;
  
  const DashboardScreen({super.key, this.language = 'ru'});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  double _monthlyIncome = 0;
  double _monthlyExpenses = 0;
  double _subscriptionCost = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
    final subscriptionProvider = Provider.of<SubscriptionProvider>(context, listen: false);

    setState(() {
      _isLoading = true;
    });

    _monthlyIncome = await transactionProvider.getMonthlyIncome();
    _monthlyExpenses = await transactionProvider.getMonthlyExpenses();
    _subscriptionCost = await subscriptionProvider.getTotalMonthlyCost();

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _importCSV() async {
    try {
      final isRu = widget.language == 'ru';
      
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true, // Важно для веб - загружает файл в память
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.single;
        String? content;
        
        // Для веб и всех платформ используем bytes
        if (file.bytes != null) {
          content = utf8.decode(file.bytes!);
        }

        if (content != null && content.isNotEmpty) {
          final parser = CSVParser();
          final transactions = parser.parseBankStatement(content);
          
          final transactionProvider = Provider.of<TransactionProvider>(context, listen: false);
          final subscriptionProvider = Provider.of<SubscriptionProvider>(context, listen: false);
          
          await transactionProvider.addTransactions(transactions);
          
          // Автоматически создаем подписки из транзакций с "подписка" в описании
          final subscriptionKeywords = ['подписка', 'subscription', 'netflix', 'spotify', 'youtube', 'premium'];
          final existingSubscriptions = subscriptionProvider.subscriptions.map((s) => s.name.toLowerCase()).toSet();
          
          for (var transaction in transactions) {
            final descLower = transaction.description.toLowerCase();
            if (subscriptionKeywords.any((keyword) => descLower.contains(keyword)) &&
                transaction.type == TransactionType.expense) {
              // Проверяем, не существует ли уже такая подписка
              if (!existingSubscriptions.contains(descLower)) {
                final subscription = Subscription(
                  name: transaction.description,
                  monthlyCost: transaction.amount,
                  nextPaymentDate: transaction.date.add(const Duration(days: 30)),
                  category: transaction.category,
                );
                await subscriptionProvider.addSubscription(subscription);
                existingSubscriptions.add(descLower);
              }
            }
          }
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(isRu 
                    ? 'Импортировано ${transactions.length} транзакций'
                    : 'Imported ${transactions.length} transactions'),
                backgroundColor: const Color(0xFF00B894),
              ),
            );
            // Обновляем данные
            await _loadData();
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(isRu 
                    ? 'Не удалось прочитать файл. Убедитесь, что файл выбран.'
                    : 'Failed to read file. Make sure the file is selected.'),
                backgroundColor: const Color(0xFFE17055),
              ),
            );
          }
        }
      }
    } catch (e) {
      final isRu = widget.language == 'ru';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isRu 
                ? 'Ошибка импорта: $e'
                : 'Import error: $e'),
            backgroundColor: const Color(0xFFE17055),
          ),
        );
      }
    }
  }

  String _formatCurrency(double amount) {
    return amount.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]} ',
    );
  }

  Future<void> _showProfileDialog(BuildContext context) async {
    final profileProvider = Provider.of<UserProfileProvider>(context, listen: false);
    final isRu = widget.language == 'ru';
    
    final firstNameController = TextEditingController(text: profileProvider.firstName);
    final lastNameController = TextEditingController(text: profileProvider.lastName);
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isRu ? 'Профиль' : 'Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Фото профиля
              GestureDetector(
                onTap: () async {
                  final result = await FilePicker.platform.pickFiles(
                    type: FileType.image,
                    withData: true,
                  );
                  
                  if (result != null && result.files.single.bytes != null) {
                    final bytes = result.files.single.bytes!;
                    final base64Image = base64Encode(bytes);
                    profileProvider.updateProfile(profileImageBase64: base64Image);
                    if (context.mounted) Navigator.pop(context);
                    _showProfileDialog(context);
                  }
                },
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF6C5CE7), width: 3),
                    image: profileProvider.profileImageBase64 != null
                        ? DecorationImage(
                            image: MemoryImage(
                              base64Decode(profileProvider.profileImageBase64!),
                            ),
                            fit: BoxFit.cover,
                          )
                        : null,
                    color: profileProvider.profileImageBase64 == null
                        ? Colors.grey[200]
                        : null,
                  ),
                  child: profileProvider.profileImageBase64 == null
                      ? const Icon(Icons.add_a_photo_rounded, size: 40, color: Colors.grey)
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: firstNameController,
                decoration: InputDecoration(
                  labelText: isRu ? 'Имя' : 'First Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: lastNameController,
                decoration: InputDecoration(
                  labelText: isRu ? 'Фамилия' : 'Last Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isRu ? 'Отмена' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              profileProvider.updateProfile(
                firstName: firstNameController.text.trim(),
                lastName: lastNameController.text.trim(),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C5CE7),
              foregroundColor: Colors.white,
            ),
            child: Text(isRu ? 'Сохранить' : 'Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRu = widget.language == 'ru';
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF6C5CE7),
              const Color(0xFFA29BFE),
              const Color(0xFFFD79A8),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Consumer<UserProfileProvider>(
                  builder: (context, profileProvider, child) {
                    final hasProfile = profileProvider.hasProfile;
                    final fullName = profileProvider.fullName;
                    final profileImage = profileProvider.profileImageBase64;
                    
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              // Фото профиля
                              GestureDetector(
                                onTap: () => _showProfileDialog(context),
                                child: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 2,
                                    ),
                                    image: profileImage != null
                                        ? DecorationImage(
                                            image: MemoryImage(
                                              base64Decode(profileImage),
                                            ),
                                            fit: BoxFit.cover,
                                            onError: (exception, stackTrace) {
                                              // Игнорируем ошибки загрузки изображения
                                            },
                                          )
                                        : null,
                                    color: profileImage == null
                                        ? Colors.white.withOpacity(0.2)
                                        : null,
                                  ),
                                  child: profileImage == null
                                      ? const Icon(
                                          Icons.person_rounded,
                                          color: Colors.white,
                                          size: 30,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      hasProfile
                                          ? (isRu ? 'Привет, ' : 'Hello, ')
                                          : (isRu ? 'Привет!' : 'Hello!'),
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      hasProfile
                                          ? fullName
                                          : (isRu ? 'Главная' : 'Home'),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                          onPressed: _loadData,
                        ),
                      ],
                    );
                  },
                ),
              ),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Consumer2<TransactionProvider, SubscriptionProvider>(
                    builder: (context, transactionProvider, subscriptionProvider, child) {
                      return FutureBuilder<Map<String, double>>(
                        future: Future.wait([
                          transactionProvider.getMonthlyIncome(),
                          transactionProvider.getMonthlyExpenses(),
                          subscriptionProvider.getTotalMonthlyCost(),
                        ]).then((values) => {
                          'income': values[0],
                          'expenses': values[1],
                          'subscriptions': values[2],
                        }),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.waiting && _isLoading) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          
                          final income = snapshot.data?['income'] ?? _monthlyIncome;
                          final expenses = snapshot.data?['expenses'] ?? _monthlyExpenses;
                          final subscriptions = snapshot.data?['subscriptions'] ?? _subscriptionCost;
                          
                          // Обновляем локальные переменные
                          if (snapshot.hasData && mounted) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) {
                                setState(() {
                                  _monthlyIncome = income;
                                  _monthlyExpenses = expenses;
                                  _subscriptionCost = subscriptions;
                                  _isLoading = false;
                                });
                              }
                            });
                          }
                          
                          return RefreshIndicator(
                            onRefresh: _loadData,
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Главная карточка баланса
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(28),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          const Color(0xFF6C5CE7),
                                          const Color(0xFFA29BFE),
                                          const Color(0xFFFD79A8).withOpacity(0.8),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(28),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF6C5CE7).withOpacity(0.4),
                                          blurRadius: 30,
                                          offset: const Offset(0, 15),
                                          spreadRadius: -5,
                                        ),
                                        BoxShadow(
                                          color: const Color(0xFFFD79A8).withOpacity(0.2),
                                          blurRadius: 20,
                                          offset: const Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isRu ? 'Общий баланс' : 'Total Balance',
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        ShaderMask(
                                          shaderCallback: (bounds) => const LinearGradient(
                                            colors: [Colors.white, Colors.white70],
                                          ).createShader(bounds),
                                          child: Text(
                                            '${_formatCurrency(_monthlyIncome - _monthlyExpenses)} ₸',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 48,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: -1.5,
                                              height: 1.1,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    isRu ? 'Доходы' : 'Income',
                                                    style: const TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '${_formatCurrency(_monthlyIncome)} ₸',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 20,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              width: 1,
                                              height: 40,
                                              color: Colors.white.withOpacity(0.3),
                                            ),
                                            Expanded(
                                              child: Padding(
                                                padding: const EdgeInsets.only(left: 16),
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      isRu ? 'Расходы' : 'Expenses',
                                                      style: const TextStyle(
                                                        color: Colors.white70,
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      '${_formatCurrency(_monthlyExpenses)} ₸',
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 20,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  // Кнопка импорта
                                  Container(
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.white,
                                          Colors.white.withOpacity(0.95),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(24),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF6C5CE7).withOpacity(0.15),
                                          blurRadius: 20,
                                          offset: const Offset(0, 8),
                                          spreadRadius: 0,
                                        ),
                                      ],
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: _importCSV,
                                        borderRadius: BorderRadius.circular(24),
                                        child: Padding(
                                          padding: const EdgeInsets.all(22),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  gradient: const LinearGradient(
                                                    colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
                                                  ),
                                                  borderRadius: BorderRadius.circular(14),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: const Color(0xFF6C5CE7).withOpacity(0.3),
                                                      blurRadius: 12,
                                                      offset: const Offset(0, 4),
                                                    ),
                                                  ],
                                                ),
                                                child: const Icon(
                                                  Icons.upload_file_rounded,
                                                  color: Colors.white,
                                                  size: 26,
                                                ),
                                              ),
                                              const SizedBox(width: 18),
                                              Text(
                                                isRu ? 'Импорт CSV выписки' : 'Import CSV Statement',
                                                style: const TextStyle(
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.w700,
                                                  color: Color(0xFF2D3436),
                                                  letterSpacing: -0.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  // Карточка подписок
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(26),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Colors.white,
                                          const Color(0xFFFD79A8).withOpacity(0.05),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(28),
                                      border: Border.all(
                                        color: const Color(0xFFFD79A8).withOpacity(0.1),
                                        width: 1,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFFFD79A8).withOpacity(0.15),
                                          blurRadius: 25,
                                          offset: const Offset(0, 10),
                                          spreadRadius: -5,
                                        ),
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.05),
                                          blurRadius: 15,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFD79A8).withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: const Icon(
                                                Icons.subscriptions_rounded,
                                                color: Color(0xFFFD79A8),
                                                size: 24,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Text(
                                              isRu ? 'Подписки в месяц' : 'Monthly Subscriptions',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF2D3436),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        ShaderMask(
                                          shaderCallback: (bounds) => const LinearGradient(
                                            colors: [Color(0xFFFD79A8), Color(0xFFFFDA79)],
                                          ).createShader(bounds),
                                          child: Text(
                                            '${_formatCurrency(_subscriptionCost)} ₸',
                                            style: const TextStyle(
                                              fontSize: 36,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                              letterSpacing: -1,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

