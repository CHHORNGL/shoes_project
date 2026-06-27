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

  static const String _cartKey = 'cart_items';
  static const String _ordersKey = 'orders';
  static const String _notificationsTodayKey = 'notifications_today';
  static const String _notificationsYesterdayKey = 'notifications_yesterday';
  static const String _favouritesKey = 'favourites';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _userEmailKey = 'user_email';

  SharedPreferences? _prefs;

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
      ..addAll(
        _readList(
          _notificationsTodayKey,
          NotificationItem.fromJson,
          fallback: _defaultNotificationsToday,
        ),
      );

    _notificationsYesterday
      ..clear()
      ..addAll(
        _readList(
          _notificationsYesterdayKey,
          NotificationItem.fromJson,
          fallback: _defaultNotificationsYesterday,
        ),
      );

    _favourites
      ..clear()
      ..addAll(_readList(_favouritesKey, Shoe.fromJson));

    _isLoggedIn = _prefs?.getBool(_isLoggedInKey) ?? false;
    _userEmail = _prefs?.getString(_userEmailKey);

    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    // Add your authentication logic here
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

  OrderItem? placeCurrentCartOrder({required double totalPrice}) {
    if (_cartItems.isEmpty) return null;

    final DateTime now = DateTime.now();
    final List<CartItem> purchasedItems = _cartItems
        .map((item) => CartItem.fromJson(item.toJson()))
        .toList();

    final OrderItem newOrder = OrderItem(
      id: _generateOrderId(now),
      items: purchasedItems,
      total: totalPrice,
      date: now,
      status: OrderStatus.confirmed,
    );

    _orders.insert(0, newOrder);
    _addOrderNotification(order: newOrder);
    _cartItems.clear();
    _saveAll();
    return newOrder;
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

  void _addOrderNotification({required OrderItem order}) {
    final CartItem firstItem = order.items.first;
    final String title = order.totalItems == 1
        ? 'Purchase Confirmed'
        : 'Order Confirmed';
    final String subtitle = order.totalItems == 1
        ? '${firstItem.shoe.name} was purchased for \$${order.total.toStringAsFixed(2)}'
        : '${order.totalItems} items were purchased for \$${order.total.toStringAsFixed(2)}';

    _notificationsToday.insert(
      0,
      NotificationItem(
        id: 'notif-${order.id}',
        title: title,
        subtitle: subtitle,
        image: firstItem.shoe.image,
        createdAt: order.date,
        type: NotificationType.orderUpdate,
      ),
    );
  }

  List<T> _readList<T>(
    String key,
    T Function(Map<String, dynamic> json) fromJson, {
    List<T> fallback = const [],
  }) {
    final String? raw = _prefs?.getString(key);
    if (raw == null || raw.isEmpty) return List<T>.from(fallback);

    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveAll() async {
    await Future.wait([
      _writeList(_cartKey, _cartItems.map((item) => item.toJson()).toList()),
      _writeList(_ordersKey, _orders.map((item) => item.toJson()).toList()),
      _writeList(
        _notificationsTodayKey,
        _notificationsToday.map((item) => item.toJson()).toList(),
      ),
      _writeList(
        _notificationsYesterdayKey,
        _notificationsYesterday.map((item) => item.toJson()).toList(),
      ),
      _writeList(
        _favouritesKey,
        _favourites.map((item) => item.toJson()).toList(),
      ),
    ]);
    notifyListeners();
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

  String _generateOrderId(DateTime now) {
    final String compactDate =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final int sequence = _orders.length + 1;
    return 'ORD-$compactDate-${sequence.toString().padLeft(3, '0')}';
  }

  static final List<NotificationItem> _defaultNotificationsToday = [
    NotificationItem(
      id: 'promo-today-1',
      title: 'We Have New Products With Offers',
      subtitle: '\$364.95 -> \$260.00',
      image: 'assets/images/shoe1.webp',
      createdAt: DateTime.now().subtract(const Duration(minutes: 6)),
      type: NotificationType.promotion,
    ),
    NotificationItem(
      id: 'promo-today-2',
      title: 'We Have New Products With Offers',
      subtitle: '\$364.95 -> \$260.00',
      image: 'assets/images/shoe2.png',
      createdAt: DateTime.now().subtract(const Duration(minutes: 26)),
      type: NotificationType.promotion,
    ),
  ];

  static final List<NotificationItem> _defaultNotificationsYesterday = [
    NotificationItem(
      id: 'promo-yesterday-1',
      title: 'We Have New Products With Offers',
      subtitle: '\$364.95 -> \$260.00',
      image: 'assets/images/shoe3.webp',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      type: NotificationType.promotion,
    ),
  ];
}
