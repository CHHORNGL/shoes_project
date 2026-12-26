import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cart_item.dart';
import '../models/notification_item.dart';
import '../models/order_item.dart';
import '../models/shoe.dart';

class AppStore extends ChangeNotifier {
  AppStore._();

  static final AppStore instance = AppStore._();
  static const double flatRateShipping = 20.90;

  static const String _cartKey = 'cart_items';
  static const String _ordersKey = 'orders';
  static const String _notificationsTodayKey = 'notifications_today';
  static const String _notificationsYesterdayKey = 'notifications_yesterday';
  static const String _favouritesKey = 'favourites';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userEmailKey = 'user_email';

  SharedPreferences? _prefs;
  bool get hasSeenWelcome => _prefs?.get('welcome_seen') == true;

  Future<void> finishWelcome() async {
    await _prefs?.setBool('welcome_seen', true);
  }

  final List<CartItem> _cartItems = [];
  final List<OrderItem> _orders = [];
  final List<NotificationItem> _notificationsToday = [];
  final List<NotificationItem> _notificationsYesterday = [];
  final List<Shoe> _favourites = [];

  bool _isLoggedIn = false;
  String? _userEmail;

  List<CartItem> get cartItems => _cartItems;
  List<OrderItem> get orders => _orders;
  List<NotificationItem> get notificationsToday => _notificationsToday;
  List<NotificationItem> get notificationsYesterday => _notificationsYesterday;
  List<Shoe> get favourites => _favourites;
  bool get isLoggedIn => _isLoggedIn;
  String? get userEmail => _userEmail;

  OrderItem? get latestOrder => _orders.isEmpty ? null : _orders.first;

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();

    _cartItems
      ..clear()
      ..addAll(_readList(_cartKey, CartItem.fromJson));

    _orders
      ..clear()
      ..addAll(_readList(_ordersKey, OrderItem.fromJson));

    _notificationsToday
      ..clear()
      ..addAll(_readList(_notificationsTodayKey, NotificationItem.fromJson));

    _notificationsYesterday
      ..clear()
      ..addAll(
        _readList(_notificationsYesterdayKey, NotificationItem.fromJson),
      );

    _favourites
      ..clear()
      ..addAll(_readList(_favouritesKey, Shoe.fromJson));

    _isLoggedIn = _prefs?.get(_isLoggedInKey) == true;
    final email = _prefs?.get(_userEmailKey);
    _userEmail = email is String ? email : null;

    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    await saveLocalProfile(email);
  }

  Future<void> saveLocalProfile(String email) async {
    _isLoggedIn = true;
    _userEmail = email;
    await _prefs?.setBool(_isLoggedInKey, true);
    await _prefs?.setString(_userEmailKey, email);
    notifyListeners();
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    _userEmail = null;
    await _prefs?.setBool(_isLoggedInKey, false);
    await _prefs?.remove(_userEmailKey);
    notifyListeners();
  }

  void addToCart(Shoe shoe, int size) {
    final int index = _cartItems.indexWhere(
      (item) => item.shoe.name == shoe.name && item.size == size,
    );

    if (index != -1) {
      _cartItems[index].quantity++;
    } else {
      _cartItems.add(CartItem(shoe: shoe, size: size));
    }

    _saveCart();
  }

  void increaseQuantity(CartItem item) {
    item.quantity++;
    _saveCart();
  }

  void decreaseQuantity(CartItem item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      _cartItems.remove(item);
    }
    _saveCart();
  }

  void removeFromCart(CartItem item) {
    _cartItems.remove(item);
    _saveCart();
  }

  double totalPrice() {
    return _cartItems.fold(
      0,
      (sum, item) => sum + (item.shoe.price * item.quantity),
    );
  }

  bool isFavourite(Shoe shoe) {
    return _favourites.any((item) => item.name == shoe.name);
  }

  void toggleFavourite(Shoe shoe) {
    if (isFavourite(shoe)) {
      _favourites.removeWhere((item) => item.name == shoe.name);
    } else {
      _favourites.add(shoe);
    }
    _saveFavourites();
  }

  void clearNotifications() {
    _notificationsToday.clear();
    _notificationsYesterday.clear();
    _saveNotifications();
  }

  void markNotificationAsRead(NotificationItem item) {
    final int todayIndex = _notificationsToday.indexWhere(
      (entry) => entry.id == item.id,
    );
    if (todayIndex != -1) {
      _notificationsToday[todayIndex] = _notificationsToday[todayIndex]
          .copyWith(isRead: true);
      _saveNotifications();
      return;
    }

    final int yesterdayIndex = _notificationsYesterday.indexWhere(
      (entry) => entry.id == item.id,
    );
    if (yesterdayIndex != -1) {
      _notificationsYesterday[yesterdayIndex] =
          _notificationsYesterday[yesterdayIndex].copyWith(isRead: true);
      _saveNotifications();
    }
  }

  @visibleForTesting
  Future<void> resetForTesting({Map<String, Object>? mockValues}) async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues(mockValues ?? {});
    _prefs = await SharedPreferences.getInstance();
    await load();
  }

  List<T> _readList<T>(
    String key,
    T Function(Map<String, dynamic> json) fromJson,
  ) {
    final raw = _prefs?.get(key);
    if (raw is! String || raw.isEmpty) return [];
    final result = <T>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return result;
      for (final item in decoded.whereType<Map<String, dynamic>>()) {
        try {
          result.add(fromJson(item));
        } on FormatException {
          continue;
        } on TypeError {
          continue;
        }
      }
    } on FormatException {
      // A broken preference should not prevent access to other saved lists.
      return result;
    }
    return result;
  }

  Future<void> _saveCart() async {
    await _writeList(
      _cartKey,
      _cartItems.map((item) => item.toJson()).toList(),
    );
    notifyListeners();
  }

  Future<void> _saveFavourites() async {
    await _writeList(
      _favouritesKey,
      _favourites.map((item) => item.toJson()).toList(),
    );
    notifyListeners();
  }

  Future<void> _saveNotifications() async {
    await Future.wait([
      _writeList(
        _notificationsTodayKey,
        _notificationsToday.map((item) => item.toJson()).toList(),
      ),
      _writeList(
        _notificationsYesterdayKey,
        _notificationsYesterday.map((item) => item.toJson()).toList(),
      ),
    ]);
    notifyListeners();
  }

  Future<void> _writeList(String key, List<Map<String, dynamic>> value) async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(key, jsonEncode(value));
  }
}
