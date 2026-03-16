import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  const productUrl = 'https://tejenn.in/products.json?limit=250';
  const collectionConfig = <String, String>{
    'daily-office-wear': 'Daily Office Wear',
    'occasions': 'Occasions',
    'wedding-guest-wear': 'Wedding Guest Wear',
  };

  final client = HttpClient()..userAgent = 'Codex Tejenn Showcase Seeder';

  Future<dynamic> fetchJson(Uri uri) async {
    final request = await client.getUrl(uri);
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    return jsonDecode(body);
  }

  final productPayload =
      await fetchJson(Uri.parse(productUrl)) as Map<String, dynamic>;
  final collectionHandles = <String, Set<String>>{};

  for (final entry in collectionConfig.entries) {
    final payload =
        await fetchJson(
              Uri.parse(
                'https://tejenn.in/collections/${entry.key}/products.json?limit=250',
              ),
            )
            as Map<String, dynamic>;

    collectionHandles[entry.key] = {
      for (final product in payload['products'] as List<dynamic>)
        (product as Map<String, dynamic>)['handle'] as String,
    };
  }

  final products =
      (productPayload['products'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map((product) {
            final variants = (product['variants'] as List<dynamic>)
                .cast<Map<String, dynamic>>();
            final variantPrices = variants.map(
              (variant) => _parsePrice(variant['price'] as String?),
            );

            return <String, dynamic>{
              'id': product['id'],
              'title': product['title'],
              'handle': product['handle'],
              'description': _plainText(product['body_html'] as String? ?? ''),
              'publishedAt': product['published_at'],
              'vendor': product['vendor'],
              'collections': [
                for (final entry in collectionHandles.entries)
                  if (entry.value.contains(product['handle'])) entry.key,
              ],
              'priceMin': variantPrices.reduce(
                (left, right) => left < right ? left : right,
              ),
              'priceMax': variantPrices.reduce(
                (left, right) => left > right ? left : right,
              ),
              'variants': [
                for (final variant in variants)
                  {
                    'title': variant['title'],
                    'price': _parsePrice(variant['price'] as String?),
                    'available': variant['available'],
                  },
              ],
              'images': [
                for (final image
                    in (product['images'] as List<dynamic>)
                        .cast<Map<String, dynamic>>())
                  _normalizeImage(image['src'] as String? ?? ''),
              ],
            };
          })
          .toList()
        ..sort(
          (left, right) => (right['publishedAt'] as String).compareTo(
            left['publishedAt'] as String,
          ),
        );

  final payload = <String, dynamic>{
    'source': {
      'site': 'https://tejenn.in/',
      'fetchedAt': DateTime.now().toUtc().toIso8601String(),
      'sessions': [
        for (final entry in collectionConfig.entries)
          {'key': entry.key, 'label': entry.value},
      ],
    },
    'products': products,
  };

  final outputFile = File('assets/data/storefront_seed.json');
  await outputFile.parent.create(recursive: true);
  await outputFile.writeAsString(
    '${const JsonEncoder.withIndent('  ').convert(payload)}\n',
  );

  client.close(force: true);
}

String _normalizeImage(String source) {
  if (source.startsWith('http')) {
    return source;
  }
  if (source.startsWith('//')) {
    return 'https:$source';
  }
  return source;
}

String _plainText(String html) {
  final withLineBreaks = html
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n');
  final withoutTags = withLineBreaks.replaceAll(RegExp(r'<[^>]+>'), ' ');

  return withoutTags
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll(RegExp(r'\r'), '')
      .replaceAll(RegExp(r'[ \t]{2,}'), ' ')
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .join('\n');
}

int _parsePrice(String? rawPrice) => double.parse(rawPrice ?? '0').round();
