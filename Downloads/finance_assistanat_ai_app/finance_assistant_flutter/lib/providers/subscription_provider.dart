import 'package:flutter/foundation.dart';
import '../models/subscription.dart';

class SubscriptionProvider with ChangeNotifier {
  List<Subscription> _subscriptions = [];
  bool _isLoading = false;

  List<Subscription> get subscriptions => _subscriptions;
  bool get isLoading => _isLoading;

  SubscriptionProvider() {
    loadSubscriptions();
  }

  Future<void> loadSubscriptions() async {
    _isLoading = true;
    notifyListeners();
    
    _subscriptions = [];
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addSubscription(Subscription subscription) async {
    _subscriptions.add(subscription);
    notifyListeners();
  }

  Future<void> deleteSubscription(int id) async {
    _subscriptions.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  Future<double> getTotalMonthlyCost() async {
    double total = 0.0;
    for (var s in _subscriptions) {
      total += s.monthlyCost;
    }
    return total;
  }
}
