import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'store_models.dart';

const freeShippingThreshold = 5000;

class StoreController extends ChangeNotifier {
  StoreController(this.seed) {
    if (seed.products.isNotEmpty) {
      final featured = seed.products.first;
      _selectedVariants[featured.handle] = featured.primaryVariant.title;
    }
    _seedDemoTrackingOrder();
  }

  static Future<StoreController> load() async {
    final raw = await rootBundle.loadString('assets/data/storefront_seed.json');
    final seed = StorefrontSeed.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    return StoreController(seed);
  }

  final StorefrontSeed seed;
  final List<CartItem> _cart = <CartItem>[];
  final Map<String, String> _selectedVariants = <String, String>{};
  final List<ClientOrder> _orders = <ClientOrder>[];
  ClientOrder? _lastOrder;

  List<CartItem> get cart => List<CartItem>.unmodifiable(_cart);

  List<ClientOrder> get orders => List<ClientOrder>.unmodifiable(_orders);

  ClientOrder? get lastOrder => _lastOrder;

  ProductVariant selectedVariantFor(TejennProduct product) {
    final title = _selectedVariants[product.handle];
    return product.variantByTitle(title ?? '') ?? product.primaryVariant;
  }

  void setSelectedVariant(TejennProduct product, String variantTitle) {
    _selectedVariants[product.handle] = variantTitle;
    notifyListeners();
  }

  void addToCart(TejennProduct product, {ProductVariant? variant}) {
    final chosen = variant ?? selectedVariantFor(product);
    final existing = _cart.where((item) {
      return item.product.handle == product.handle &&
          item.variant.title == chosen.title;
    }).firstOrNull;

    if (existing != null) {
      existing.quantity += 1;
    } else {
      _cart.add(CartItem(product: product, variant: chosen));
    }
    notifyListeners();
  }

  void updateQuantity(CartItem target, int quantity) {
    final item = _cart.where((entry) {
      return entry.product.handle == target.product.handle &&
          entry.variant.title == target.variant.title;
    }).firstOrNull;

    if (item == null) {
      return;
    }

    if (quantity <= 0) {
      _cart.remove(item);
    } else {
      item.quantity = quantity;
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  int get subtotal => _cart.fold<int>(0, (sum, item) => sum + item.lineTotal);

  int shippingFeeFor(int rawSubtotal) =>
      rawSubtotal >= freeShippingThreshold ? 0 : 149;

  int get shippingFee => shippingFeeFor(subtotal);

  int get total => subtotal + shippingFee;

  List<TejennProduct> featuredProducts({int count = 6}) {
    return seed.products.take(count).toList();
  }

  List<TejennProduct> collectionProducts(String collection) {
    return seed.products
        .where((product) => product.collections.contains(collection))
        .toList();
  }

  List<TejennProduct> shopProducts({
    String collection = 'all',
    String query = '',
  }) {
    final normalized = query.trim().toLowerCase();
    final source = switch (collection) {
      'all' => seed.products,
      'latest' => seed.products.take(16).toList(),
      _ => collectionProducts(collection),
    };

    if (normalized.isEmpty) {
      return source;
    }

    return source.where((product) {
      final haystack = '${product.title} ${product.description}'.toLowerCase();
      return haystack.contains(normalized);
    }).toList();
  }

  TejennProduct? productByHandle(String handle) {
    return seed.products
        .where((product) => product.handle == handle)
        .firstOrNull;
  }

  List<TejennProduct> relatedProducts(TejennProduct product) {
    final collectionMatches = seed.products
        .where((candidate) {
          if (candidate.handle == product.handle) {
            return false;
          }
          return candidate.collections.any(product.collections.contains);
        })
        .take(4)
        .toList();

    if (collectionMatches.isNotEmpty) {
      return collectionMatches;
    }

    return seed.products
        .where((candidate) => candidate.handle != product.handle)
        .take(4)
        .toList();
  }

  ClientOrder placeOrder({
    required String name,
    required String email,
    required String phone,
    required String address,
    required PaymentMethod paymentMethod,
  }) {
    final createdAt = DateTime.now();
    final items = _cart
        .map(
          (item) => CartItem(
            product: item.product,
            variant: item.variant,
            quantity: item.quantity,
          ),
        )
        .toList();
    final subtotalValue = subtotal;
    final order = ClientOrder(
      id: 'TJN-${createdAt.millisecondsSinceEpoch.toString().substring(7)}',
      trackingCode:
          'TRK${createdAt.millisecondsSinceEpoch.toString().substring(6)}',
      createdAt: createdAt,
      name: name,
      email: email,
      phone: phone,
      address: address,
      paymentMethod: paymentMethod,
      stage: TrackingStage.placed,
      items: items,
      subtotal: subtotalValue,
      shippingFee: shippingFeeFor(subtotalValue),
    );

    _orders.insert(0, order);
    _lastOrder = order;
    _cart.clear();
    notifyListeners();
    return order;
  }

  ClientOrder? findOrder(String orderId) {
    final normalized = orderId.trim().toLowerCase();
    return _orders
        .where((order) => order.id.toLowerCase() == normalized)
        .firstOrNull;
  }

  List<TrackingStage> trackingStagesFor(ClientOrder order) {
    switch (order.stage) {
      case TrackingStage.placed:
        return const [TrackingStage.placed];
      case TrackingStage.styled:
        return const [TrackingStage.placed, TrackingStage.styled];
      case TrackingStage.packed:
        return const [
          TrackingStage.placed,
          TrackingStage.styled,
          TrackingStage.packed,
        ];
      case TrackingStage.shipped:
        return const [
          TrackingStage.placed,
          TrackingStage.styled,
          TrackingStage.packed,
          TrackingStage.shipped,
        ];
      case TrackingStage.delivered:
        return TrackingStage.values;
    }
  }

  List<OrderMessage> messagesFor(ClientOrder order) {
    return <OrderMessage>[
      OrderMessage(
        channel: 'Email',
        title: 'Thank you, ${order.name.split(' ').first}',
        body:
            'Your TeJenn order ${order.id} is confirmed for ${currencyFormatter.format(order.total)}. Payment mode: ${order.paymentMethod.label}.',
      ),
      OrderMessage(
        channel: 'SMS',
        title: 'Order confirmation sent',
        body:
            'TeJenn: ${order.id} is placed. We will share dispatch and tracking details on email and WhatsApp.',
      ),
      OrderMessage(
        channel: 'Tracking',
        title: 'Tracking code ready',
        body:
            'Track your order with ${order.trackingCode}. Express delivery support remains available on +91 78451 29667.',
      ),
    ];
  }

  void _seedDemoTrackingOrder() {
    final product = seed.products.firstWhere(
      (candidate) => candidate.handle == 'ravya',
      orElse: () => seed.products.first,
    );
    final variant = product.primaryVariant;
    final items = <CartItem>[
      CartItem(product: product, variant: variant, quantity: 1),
    ];
    _orders.add(
      ClientOrder(
        id: 'TJN-2380',
        trackingCode: 'TRK2380LIVE',
        createdAt: DateTime(2026, 3, 5, 14, 30),
        name: 'Riya Menon',
        email: 'riya.menon@email.com',
        phone: '+91 90000 00000',
        address: '24 Cathedral Road, Chennai 600086',
        paymentMethod: PaymentMethod.card,
        stage: TrackingStage.shipped,
        items: items,
        subtotal: variant.price,
        shippingFee: shippingFeeFor(variant.price),
      ),
    );
  }
}

extension _IterableX<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
