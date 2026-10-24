import 'dart:async';
import 'package:flutter/material.dart';
import '../data/api_client.dart';
import '../data/api_contract.dart';
import '../data/laravel_api.dart';
import '../data/miti.dart';
import '../data/platform_token_store.dart';
import '../data/models.dart';
import 'l10n.dart';

class AppController extends ChangeNotifier {
  AppController(
      {ForeverApi? repository, ApiClient? apiClient, MitiApi? mitiApi}) {
    client = repository == null
        ? apiClient ?? ApiClient(store: const PlatformTokenStore())
        : apiClient;
    api = repository ?? LaravelApi(client!);
    miti = mitiApi ?? (client == null ? null : LaravelMitiApi(client!));
    client?.onSessionExpired = () {
      authenticated = false;
      unreadNotifications = 0;
      clearCart();
      notifyListeners();
    };
  }
  late final ForeverApi api;

  /// The MITI learning module; null only in tests without an API.
  late final MitiApi? miti;
  late final ApiClient? client;
  AppLanguage language = AppLanguage.ru;
  bool initialized = false, authenticated = false;
  int unreadNotifications = 0;
  String? startupError;
  final Map<String, CartLine> _cart = {};
  String? _quotedTotal, _quotedPv;
  List<CartLine> get cartLines => List.unmodifiable(_cart.values);
  int get cartCount =>
      _cart.values.fold(0, (total, line) => total + line.quantity);
  String get cartTotal => _quotedTotal ?? '0.00';
  String get cartPv => _quotedPv ?? '0.00';
  String get currency => client?.region == 'KZ' ? 'KZT' : 'UZS';
  Future<void> initialize() async {
    startupError = null;
    try {
      if (client == null) {
        authenticated = true;
      } else {
        await client!.restore();
        language = client!.locale == 'kk'
            ? AppLanguage.kz
            : client!.locale == 'uz'
                ? AppLanguage.uz
                : AppLanguage.ru;
        if (client!.hasSession) {
          try {
            await authenticate();
          } on ApiException catch (error) {
            if (error.status != 401) rethrow;
          }
        }
      }
    } catch (error) {
      startupError = error.toString();
    }
    initialized = true;
    notifyListeners();
  }

  Future<void> authenticate() async {
    await client!.get('/auth/me');
    language = client!.locale == 'kk'
        ? AppLanguage.kz
        : client!.locale == 'uz'
            ? AppLanguage.uz
            : AppLanguage.ru;
    authenticated = true;
    notifyListeners();
    if (client!.user?['role'] == 'partner') await reloadCart();
  }

  Future<void> logout() async {
    try {
      await client?.logout();
    } finally {
      authenticated = false;
      unreadNotifications = 0;
      clearCart();
    }
  }

  Future<void> refreshNotificationCount() async {
    if (client == null) return;
    try {
      final data = await client!.get('/notifications/unread-count');
      if (!authenticated) return;
      unreadNotifications = (data['count'] as num?)?.toInt() ?? 0;
      notifyListeners();
    } catch (_) {
      // Keep the last known count if the network is temporarily unavailable.
    }
  }

  void setLanguage(AppLanguage value) {
    if (value == language) return;
    language = value;
    if (client != null) {
      unawaited(
          client!.saveLocale(value == AppLanguage.kz ? 'kk' : value.name));
      client!.request('POST', '/locale', data: {
        'locale': client!.locale
      }).catchError((_) => <String, dynamic>{});
    }
    notifyListeners();
  }

  Future<void> addToCart(Product product, {int quantity = 1}) async {
    if (client != null) {
      await client!.request('POST', '/${client!.locale}/cart', data: {
        'type': 'product_purchase',
        'product_id': int.parse(product.id),
        'quantity': quantity
      });
      await reloadCart();
    } else {
      final current = _cart[product.id]?.quantity ?? 0;
      _cart[product.id] =
          CartLine(product: product, quantity: current + quantity);
      notifyListeners();
    }
  }

  Future<void> reloadCart() async {
    if (client == null) return;
    final data = await client!.get('/${client!.locale}/cart');
    final quote = data['quote'] as JsonMap;
    _cart.clear();
    final repository = api as LaravelApi;
    for (final raw in quote['lines'] as List) {
      final line = raw as JsonMap;
      final product = repository.product(line, cartId: line['id'].toString());
      _cart[product.id] =
          CartLine(product: product, quantity: line['quantity']);
    }
    _quotedTotal = decimalValue(quote['localTotal']);
    _quotedPv = decimalValue(quote['points']);
    notifyListeners();
  }

  Future<void> changeQuantity(String productId, int quantity) async {
    if (!_cart.containsKey(productId)) return;
    if (client != null) {
      await client!.request('PATCH',
          '/${client!.locale}/cart/${_cart[productId]!.product.cartId}',
          data: {'quantity': quantity});
      await reloadCart();
    } else {
      if (quantity <= 0) {
        _cart.remove(productId);
      } else {
        _cart[productId] = _cart[productId]!.copyWith(quantity: quantity);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _cart.clear();
    _quotedTotal = null;
    _quotedPv = null;
    notifyListeners();
  }

  @override
  void dispose() {
    client?.close();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({super.key, required super.notifier, required super.child});
  static AppController watch(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
