import 'package:intl/intl.dart';

final currencyFormatter = NumberFormat.currency(
  locale: 'en_IN',
  symbol: 'Rs. ',
  decimalDigits: 0,
);

class StorefrontSeed {
  StorefrontSeed({required this.source, required this.products});

  factory StorefrontSeed.fromJson(Map<String, dynamic> json) {
    return StorefrontSeed(
      source: SourceInfo.fromJson(json['source'] as Map<String, dynamic>),
      products: (json['products'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(TejennProduct.fromJson)
          .toList(),
    );
  }

  final SourceInfo source;
  final List<TejennProduct> products;
}

class SourceInfo {
  SourceInfo({
    required this.site,
    required this.fetchedAt,
    required this.sessions,
  });

  factory SourceInfo.fromJson(Map<String, dynamic> json) {
    return SourceInfo(
      site: json['site'] as String,
      fetchedAt: DateTime.parse(json['fetchedAt'] as String),
      sessions: (json['sessions'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(SourceSession.fromJson)
          .toList(),
    );
  }

  final String site;
  final DateTime fetchedAt;
  final List<SourceSession> sessions;
}

class SourceSession {
  SourceSession({required this.key, required this.label});

  factory SourceSession.fromJson(Map<String, dynamic> json) {
    return SourceSession(
      key: json['key'] as String,
      label: json['label'] as String,
    );
  }

  final String key;
  final String label;
}

class TejennProduct {
  TejennProduct({
    required this.id,
    required this.title,
    required this.handle,
    required this.description,
    required this.publishedAt,
    required this.vendor,
    required this.collections,
    required this.priceMin,
    required this.priceMax,
    required this.variants,
    required this.images,
  });

  factory TejennProduct.fromJson(Map<String, dynamic> json) {
    return TejennProduct(
      id: json['id'] as int,
      title: json['title'] as String,
      handle: json['handle'] as String,
      description: json['description'] as String,
      publishedAt: DateTime.parse(json['publishedAt'] as String),
      vendor: json['vendor'] as String? ?? 'TeJenn',
      collections: (json['collections'] as List<dynamic>).cast<String>(),
      priceMin: json['priceMin'] as int,
      priceMax: json['priceMax'] as int,
      variants: (json['variants'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(ProductVariant.fromJson)
          .toList(),
      images: (json['images'] as List<dynamic>).cast<String>(),
    );
  }

  final int id;
  final String title;
  final String handle;
  final String description;
  final DateTime publishedAt;
  final String vendor;
  final List<String> collections;
  final int priceMin;
  final int priceMax;
  final List<ProductVariant> variants;
  final List<String> images;

  ProductVariant get primaryVariant => variants.first;

  ProductVariant? variantByTitle(String title) {
    for (final variant in variants) {
      if (variant.title == title) {
        return variant;
      }
    }
    return null;
  }

  String get heroImage => images.isEmpty ? '' : images.first;

  String get secondaryImage => images.length > 1 ? images[1] : heroImage;

  List<String> get descriptionLines => description
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();

  String get metaLine => descriptionLines.take(2).join(' • ');

  List<String> get detailBullets {
    final remaining = descriptionLines.length > 2
        ? descriptionLines.skip(2).toList()
        : descriptionLines;
    return remaining.isEmpty ? <String>[title] : remaining;
  }

  String get previewLine => detailBullets.first;

  String get priceLabel {
    if (priceMin == priceMax) {
      return currencyFormatter.format(priceMin);
    }
    return '${currencyFormatter.format(priceMin)} - ${currencyFormatter.format(priceMax)}';
  }

  String get primaryCollectionLabel {
    if (collections.contains('daily-office-wear')) {
      return 'Daily Office Wear';
    }
    if (collections.contains('occasions')) {
      return 'Occasions';
    }
    if (collections.contains('wedding-guest-wear')) {
      return 'Wedding Guest Wear';
    }
    return 'Latest Drop';
  }
}

class ProductVariant {
  ProductVariant({
    required this.title,
    required this.price,
    required this.available,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      title: json['title'] as String,
      price: json['price'] as int,
      available: json['available'] as bool,
    );
  }

  final String title;
  final int price;
  final bool available;
}

class CartItem {
  CartItem({required this.product, required this.variant, this.quantity = 1});

  final TejennProduct product;
  final ProductVariant variant;
  int quantity;

  int get lineTotal => variant.price * quantity;
}

enum PaymentMethod {
  upi('UPI', 'Fast QR and mobile payments'),
  card('Card', 'Credit and debit cards'),
  netBanking('Net Banking', 'Bank redirect checkout');

  const PaymentMethod(this.label, this.caption);

  final String label;
  final String caption;
}

enum TrackingStage {
  placed('Order placed', 'Your order is confirmed.'),
  styled('Style review', 'TeJenn is reviewing sizing and dispatch notes.'),
  packed('Packed', 'Your order is packed and ready for carrier handoff.'),
  shipped('Shipped', 'Tracking has been generated and shared.'),
  delivered('Delivered', 'Your order has been delivered successfully.');

  const TrackingStage(this.label, this.description);

  final String label;
  final String description;
}

class ClientOrder {
  ClientOrder({
    required this.id,
    required this.trackingCode,
    required this.createdAt,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.paymentMethod,
    required this.stage,
    required this.items,
    required this.subtotal,
    required this.shippingFee,
  });

  final String id;
  final String trackingCode;
  final DateTime createdAt;
  final String name;
  final String email;
  final String phone;
  final String address;
  final PaymentMethod paymentMethod;
  final TrackingStage stage;
  final List<CartItem> items;
  final int subtotal;
  final int shippingFee;

  int get total => subtotal + shippingFee;
}

class OrderMessage {
  const OrderMessage({
    required this.channel,
    required this.title,
    required this.body,
  });

  final String channel;
  final String title;
  final String body;
}
