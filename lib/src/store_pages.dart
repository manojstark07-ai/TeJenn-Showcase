import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'store_models.dart';
import 'store_scope.dart';
import 'store_shell.dart';
import 'store_widgets.dart';

final orderDateFormatter = DateFormat('dd MMM yyyy, hh:mm a');

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.watch(context);
    final featured = controller.featuredProducts(count: 8);
    final dailyPick =
        controller.collectionProducts('daily-office-wear').firstOrNull ??
        featured.first;
    final occasionPick =
        controller.collectionProducts('occasions').firstOrNull ?? featured[1];
    final weddingPick =
        controller.collectionProducts('wedding-guest-wear').firstOrNull ??
        featured[2];

    return StoreShell(
      currentPath: '/',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HomeHero(
            heroProduct: featured.first,
            secondaryProducts: [dailyPick, weddingPick],
            carouselProducts: featured.take(5).toList(),
          ),
          const SizedBox(height: 24),
          GlassPanel(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  eyebrow: 'Shop By Session',
                  title: 'Shop by mood, setting and celebration.',
                  subtitle:
                      'Move through everyday drapes, festive statements and wedding guest edits with a simpler, more polished browsing experience.',
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cards = [
                      for (final session in controller.seed.source.sessions)
                        SessionCard(
                          title: session.label,
                          productCount: controller
                              .collectionProducts(session.key)
                              .length,
                          image:
                              controller
                                  .collectionProducts(session.key)
                                  .firstOrNull
                                  ?.heroImage ??
                              '',
                          subtitle: _sessionSubtitle(session.key),
                          onTap: () {
                            Navigator.of(
                              context,
                            ).pushNamed('/collections/${session.key}');
                          },
                        ),
                      SessionCard(
                        title: 'Latest Drops',
                        productCount: controller
                            .featuredProducts(count: 12)
                            .length,
                        image: controller
                            .featuredProducts(count: 12)
                            .first
                            .heroImage,
                        subtitle:
                            'Fresh arrivals for wardrobes that move between soft mornings and celebration lights.',
                        onTap: () => Navigator.of(context).pushNamed('/shop'),
                      ),
                    ];
                    return _CardWrap(
                      maxWidth: constraints.maxWidth,
                      childWidth: constraints.maxWidth < 860
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 36) / 3,
                      children: cards,
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          GlassPanel(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  eyebrow: 'New Arrivals',
                  title: 'Fresh pieces from the TeJenn edit.',
                  subtitle:
                      'Discover premium silks, handloom textures and standout drapes chosen for festive dressing, special gatherings and refined everyday wear.',
                ),
                const SizedBox(height: 20),
                ResponsiveProductGrid(
                  products: featured,
                  onView: (product) => Navigator.of(
                    context,
                  ).pushNamed('/product/${product.handle}'),
                  onAdd: (product) {
                    controller.addToCart(product);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${product.title} added to bag.')),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          GlassPanel(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  eyebrow: 'Style Notes',
                  title:
                      'Dressing ideas for workdays, festive evenings and wedding moments.',
                  subtitle:
                      'Explore styling-led edits that guide customers into the right collection without making the storefront feel heavy.',
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cards = <Widget>[
                      _StoryFeatureCard(
                        title: 'Soft starts, polished finish',
                        body:
                            'Build easy weekday dressing with breathable cottons, lighter textures and understated borders that carry effortlessly from meetings to dinner plans.',
                        image: dailyPick.heroImage,
                        ctaLabel: 'Explore Daily Wear',
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed('/collections/daily-office-wear'),
                      ),
                      _StoryFeatureCard(
                        title: 'Wedding guest glow',
                        body:
                            'Browse richer silks, zari accents and festive color stories selected for intimate ceremonies, reception evenings and special family celebrations.',
                        image: weddingPick.heroImage,
                        ctaLabel: 'Browse Wedding Guest Wear',
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed('/collections/wedding-guest-wear'),
                      ),
                      _StoryFeatureCard(
                        title: 'Occasion-ready statements',
                        body:
                            'For parties and celebratory dinners, move into brighter palettes, texture play and statement drapes that hold attention with ease.',
                        image: occasionPick.heroImage,
                        ctaLabel: 'View Occasion Picks',
                        onTap: () => Navigator.of(
                          context,
                        ).pushNamed('/collections/occasions'),
                      ),
                    ];
                    return _CardWrap(
                      maxWidth: constraints.maxWidth,
                      childWidth: constraints.maxWidth < 860
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 24) / 2,
                      children: cards,
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          GlassPanel(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  eyebrow: 'The TeJenn Promise',
                  title:
                      'Crafted detail, attentive support and a smoother path to checkout.',
                  subtitle:
                      'Everything essential is visible early, from delivery timelines to exchange guidance and direct customer support.',
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cards = <Widget>[
                      const _InfoCard(
                        title: 'Dispatch & Delivery',
                        body:
                            'Orders are usually dispatched within two to three days, with support available for urgent requests.',
                      ),
                      const _InfoCard(
                        title: 'Free Shipping',
                        body:
                            'Orders above Rs. 5000 unlock complimentary shipping, with the threshold clearly reflected in bag and checkout.',
                      ),
                      const _InfoCard(
                        title: 'Exchange Guidance',
                        body:
                            'If there is an issue with your order, reach out within the stated window with an unboxing video so the team can assist promptly.',
                      ),
                      const _InfoCard(
                        title: 'Direct Support',
                        body:
                            'Reach TeJenn on phone or email for delivery questions, order updates, styling help and occasion-based recommendations.',
                      ),
                    ];
                    return _CardWrap(
                      maxWidth: constraints.maxWidth,
                      childWidth: constraints.maxWidth < 860
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 24) / 2,
                      children: cards,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ShopPage extends StatefulWidget {
  const ShopPage({super.key, this.collectionSlug = 'all'});

  final String collectionSlug;

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  late String _selectedCollection = widget.collectionSlug;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.watch(context);
    final products = controller.shopProducts(
      collection: _selectedCollection,
      query: _query,
    );

    return StoreShell(
      currentPath: '/shop',
      child: GlassPanel(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader(
              eyebrow: 'Shop',
              title: 'Browse the full TeJenn collection.',
              subtitle:
                  'Search by name, fabric, mood or occasion and move directly into the pieces that fit your day, celebration or gifting list.',
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ChoiceChip(
                  label: const Text('All Products'),
                  selected: _selectedCollection == 'all',
                  onSelected: (_) =>
                      setState(() => _selectedCollection = 'all'),
                ),
                ChoiceChip(
                  label: const Text('Latest'),
                  selected: _selectedCollection == 'latest',
                  onSelected: (_) =>
                      setState(() => _selectedCollection = 'latest'),
                ),
                for (final session in controller.seed.source.sessions)
                  ChoiceChip(
                    label: Text(session.label),
                    selected: _selectedCollection == session.key,
                    onSelected: (_) =>
                        setState(() => _selectedCollection = session.key),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Search by name, fabric, color or occasion',
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${products.length} products',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const InfoPill(label: 'Express delivery support available'),
              ],
            ),
            const SizedBox(height: 20),
            if (products.isEmpty)
              const _EmptyState(
                title: 'No products found',
                subtitle:
                    'Try a different search term or switch the collection filter.',
              )
            else
              ResponsiveProductGrid(
                products: products,
                onView: (product) => Navigator.of(
                  context,
                ).pushNamed('/product/${product.handle}'),
                onAdd: (product) {
                  controller.addToCart(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${product.title} added to bag.')),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class ProductPage extends StatefulWidget {
  const ProductPage({super.key, required this.handle});

  final String handle;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int _imageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.watch(context);
    final product = controller.productByHandle(widget.handle);

    if (product == null) {
      return const StoreShell(
        currentPath: '/shop',
        child: _EmptyState(
          title: 'Product not found',
          subtitle: 'The requested TeJenn product could not be found.',
        ),
      );
    }

    final selectedVariant = controller.selectedVariantFor(product);
    final related = controller.relatedProducts(product);

    return StoreShell(
      currentPath: '/shop',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassPanel(
            padding: const EdgeInsets.all(24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stacked = constraints.maxWidth < 1060;
                final gallery = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(30),
                      child: AspectRatio(
                        aspectRatio: 0.82,
                        child: product.images.isEmpty
                            ? const ColoredBox(color: Color(0xFFF2EDF8))
                            : Image.network(
                                product.images[_imageIndex.clamp(
                                  0,
                                  product.images.length - 1,
                                )],
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const ColoredBox(
                                    color: Color(0xFFF2EDF8),
                                    child: Center(
                                      child: Icon(Icons.image_outlined),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                    if (product.images.length > 1) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 84,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: product.images.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 10),
                          itemBuilder: (context, index) {
                            final selected = _imageIndex == index;
                            return GestureDetector(
                              onTap: () => setState(() => _imageIndex = index),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                width: 74,
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0xFF0F9FA1)
                                        : const Color(
                                            0xFF1C1632,
                                          ).withValues(alpha: 0.1),
                                    width: selected ? 2 : 1,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.network(
                                    product.images[index],
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const ColoredBox(
                                        color: Color(0xFFF2EDF8),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ],
                );

                final detail = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InfoPill(label: product.primaryCollectionLabel),
                    const SizedBox(height: 14),
                    Text(
                      product.title,
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      product.priceLabel,
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      product.metaLine,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Select variant',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final variant in product.variants)
                          ChoiceChip(
                            label: Text(variant.title),
                            selected: selectedVariant.title == variant.title,
                            onSelected: (_) => controller.setSelectedVariant(
                              product,
                              variant.title,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    for (final detail in product.detailBullets.take(4)) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 7),
                            child: Icon(
                              Icons.fiber_manual_record_rounded,
                              size: 10,
                              color: Color(0xFF0F9FA1),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              detail,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 18),
                    const Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        InfoPill(label: 'Ships in 2-3 days'),
                        InfoPill(label: 'Free shipping above Rs. 5000'),
                        InfoPill(label: 'Support on +91 78451 29667'),
                      ],
                    ),
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: () {
                        controller.addToCart(product);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${product.title} added to bag.'),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        backgroundColor: const Color(0xFF18142C),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Add to bag'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed('/checkout'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                      ),
                      child: const Text('Go to checkout'),
                    ),
                  ],
                );

                if (stacked) {
                  return Column(
                    children: [gallery, const SizedBox(height: 20), detail],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: gallery),
                    const SizedBox(width: 24),
                    Expanded(flex: 4, child: detail),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          GlassPanel(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  eyebrow: 'Related',
                  title: 'More pieces with a similar mood.',
                  subtitle:
                      'Continue browsing through complementary drapes, richer occasion edits and pieces that sit naturally beside your current pick.',
                ),
                const SizedBox(height: 18),
                ResponsiveProductGrid(
                  products: related,
                  onView: (item) => Navigator.of(
                    context,
                  ).pushNamed('/product/${item.handle}'),
                  onAdd: (item) {
                    controller.addToCart(item);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${item.title} added to bag.')),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.watch(context);
    final bagRecommendations = controller
        .featuredProducts(count: 6)
        .where((product) {
          return controller.cart.every(
            (item) => item.product.handle != product.handle,
          );
        })
        .take(3)
        .toList();

    return StoreShell(
      currentPath: '/cart',
      child: controller.cart.isEmpty
          ? const GlassPanel(
              padding: EdgeInsets.all(28),
              child: _EmptyState(
                title: 'Your bag is empty',
                subtitle:
                    'Browse the catalog and add a few TeJenn pieces to continue.',
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final items = GlassPanel(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeader(
                        eyebrow: 'Bag',
                        title: 'Your selected pieces.',
                        subtitle:
                            'Review quantities, confirm your chosen variants and move into checkout when everything feels right.',
                      ),
                      const SizedBox(height: 20),
                      for (final item in controller.cart) ...[
                        _CartLineItem(item: item),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                );
                final summary = CartSummaryCard(
                  subtotal: controller.subtotal,
                  shippingFee: controller.shippingFee,
                  ctaLabel: 'Proceed to checkout',
                  onPressed: () => Navigator.of(context).pushNamed('/checkout'),
                );
                final topSection = constraints.maxWidth < 1020
                    ? Column(
                        children: [items, const SizedBox(height: 20), summary],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: items),
                          const SizedBox(width: 24),
                          SizedBox(width: 360, child: summary),
                        ],
                      );

                return Column(
                  children: [
                    topSection,
                    const SizedBox(height: 24),
                    GlassPanel(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(
                            eyebrow: 'Complete The Edit',
                            title:
                                'Pieces that pair beautifully with your bag.',
                            subtitle:
                                'A few more options to round out the moment, whether you are dressing for workdays, family functions or evening celebrations.',
                          ),
                          const SizedBox(height: 18),
                          ResponsiveProductGrid(
                            products: bagRecommendations,
                            onView: (product) => Navigator.of(
                              context,
                            ).pushNamed('/product/${product.handle}'),
                            onAdd: (product) {
                              controller.addToCart(product);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${product.title} added to bag.',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Priya Raman');
  final _emailController = TextEditingController(
    text: 'ananya.raman@email.com',
  );
  final _phoneController = TextEditingController(text: '+91 98765 43210');
  final _addressController = TextEditingController(
    text: '12 Lotus Avenue, Mylapore, Chennai 600004',
  );
  PaymentMethod _paymentMethod = PaymentMethod.upi;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.watch(context);
    if (controller.cart.isEmpty) {
      return const StoreShell(
        currentPath: '/checkout',
        child: GlassPanel(
          padding: EdgeInsets.all(28),
          child: _EmptyState(
            title: 'No items to checkout',
            subtitle: 'Add products to your bag before starting checkout.',
          ),
        ),
      );
    }

    return StoreShell(
      currentPath: '/checkout',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final form = GlassPanel(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SectionHeader(
                    eyebrow: 'Checkout',
                    title: 'Checkout with ease.',
                    subtitle:
                        'Add delivery details, choose a payment method and confirm your order in a calm, focused checkout flow.',
                  ),
                  const SizedBox(height: 20),
                  _CheckoutField(
                    controller: _nameController,
                    label: 'Customer name',
                    icon: Icons.person_outline_rounded,
                  ),
                  const SizedBox(height: 12),
                  _CheckoutField(
                    controller: _emailController,
                    label: 'Email',
                    icon: Icons.mail_outline_rounded,
                  ),
                  const SizedBox(height: 12),
                  _CheckoutField(
                    controller: _phoneController,
                    label: 'Phone / WhatsApp',
                    icon: Icons.phone_iphone_rounded,
                  ),
                  const SizedBox(height: 12),
                  _CheckoutField(
                    controller: _addressController,
                    label: 'Shipping address',
                    icon: Icons.location_on_outlined,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Payment method',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final method in PaymentMethod.values)
                        _PaymentOptionCard(
                          method: method,
                          selected: _paymentMethod == method,
                          onTap: () => setState(() => _paymentMethod = method),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
          final summary = CartSummaryCard(
            subtotal: controller.subtotal,
            shippingFee: controller.shippingFee,
            ctaLabel: 'Place order',
            onPressed: () {
              if (!_formKey.currentState!.validate()) {
                return;
              }
              controller.placeOrder(
                name: _nameController.text.trim(),
                email: _emailController.text.trim(),
                phone: _phoneController.text.trim(),
                address: _addressController.text.trim(),
                paymentMethod: _paymentMethod,
              );
              Navigator.of(context).pushReplacementNamed('/order-success');
            },
          );

          if (constraints.maxWidth < 1020) {
            return Column(
              children: [form, const SizedBox(height: 20), summary],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 6, child: form),
              const SizedBox(width: 24),
              SizedBox(width: 360, child: summary),
            ],
          );
        },
      ),
    );
  }
}

class OrderSuccessPage extends StatelessWidget {
  const OrderSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.watch(context);
    final order = controller.lastOrder;
    if (order == null) {
      return const StoreShell(
        currentPath: '/order-success',
        child: GlassPanel(
          padding: EdgeInsets.all(28),
          child: _EmptyState(
            title: 'No recent order',
            subtitle: 'Complete checkout to view the order success page.',
          ),
        ),
      );
    }

    return StoreShell(
      currentPath: '/order-success',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassPanel(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const InfoPill(label: 'Order confirmed'),
                const SizedBox(height: 14),
                Text(
                  'Thank you, ${order.name.split(' ').first}.',
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const SizedBox(height: 10),
                Text(
                  'Order ${order.id} is confirmed for ${currencyFormatter.format(order.total)}. A confirmation email and order update message are on the way, and tracking will stay available from your order page.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    InfoPill(label: 'Tracking ${order.trackingCode}'),
                    InfoPill(label: order.paymentMethod.label),
                    InfoPill(label: orderDateFormatter.format(order.createdAt)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final summary = GlassPanel(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order summary',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    for (final item in order.items) ...[
                      Text(
                        '${item.product.title} × ${item.quantity}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        item.variant.title,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 8),
                    ],
                    const Divider(height: 24),
                    Text(
                      'Delivery to',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      order.address,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () =>
                          Navigator.of(context).pushNamed('/track'),
                      child: const Text('Track this order'),
                    ),
                  ],
                ),
              );
              final messages = GlassPanel(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer notifications',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    for (final message in controller.messagesFor(order)) ...[
                      MessageCard(message: message),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
              );

              if (constraints.maxWidth < 1020) {
                return Column(
                  children: [summary, const SizedBox(height: 20), messages],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: summary),
                  const SizedBox(width: 24),
                  Expanded(flex: 5, child: messages),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class TrackingPage extends StatefulWidget {
  const TrackingPage({super.key});

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage> {
  late final TextEditingController _orderController;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    final controller = StoreScope.read(context);
    _orderController = TextEditingController(
      text: controller.lastOrder?.id ?? 'TJN-2380',
    );
    _initialized = true;
  }

  @override
  void dispose() {
    _orderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.watch(context);
    final order = controller.findOrder(_orderController.text.trim());

    return StoreShell(
      currentPath: '/track',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassPanel(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  eyebrow: 'Tracking',
                  title: 'Track your TeJenn order.',
                  subtitle:
                      'Enter your order ID to view the latest movement, tracking reference and delivery updates.',
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _orderController,
                        decoration: const InputDecoration(
                          labelText: 'Order ID',
                          prefixIcon: Icon(Icons.local_shipping_outlined),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: () => setState(() {}),
                      child: const Text('Track order'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'You can also try the order ID `TJN-2380`.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (order == null)
            const GlassPanel(
              padding: EdgeInsets.all(28),
              child: _EmptyState(
                title: 'Order not found',
                subtitle:
                    'Check the order ID or place a new order through checkout.',
              ),
            )
          else
            GlassPanel(
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final summary = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InfoPill(label: 'Tracking ${order.trackingCode}'),
                      const SizedBox(height: 14),
                      Text(
                        order.id,
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Order placed on ${orderDateFormatter.format(order.createdAt)}',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Customer: ${order.name}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        order.address,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  );
                  final timeline = Column(
                    children: [
                      for (final stage in TrackingStage.values) ...[
                        TrackingTile(
                          stage: stage,
                          active: controller
                              .trackingStagesFor(order)
                              .contains(stage),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ],
                  );

                  if (constraints.maxWidth < 1020) {
                    return Column(
                      children: [summary, const SizedBox(height: 20), timeline],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: summary),
                      const SizedBox(width: 24),
                      Expanded(flex: 5, child: timeline),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StoreShell(
      currentPath: '/contact',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassPanel(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  eyebrow: 'Contact',
                  title: 'Reach TeJenn.',
                  subtitle:
                      'For shipping help, delivery updates, exchange guidance or product questions, connect with the team directly.',
                ),
                const SizedBox(height: 16),
                const Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    InfoPill(label: '+91 78451 29667'),
                    InfoPill(label: 'tejenn@tejenn.in'),
                    InfoPill(label: 'tejennthelabel@gmail.com'),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'We design and curate women\'s clothing and accessories that blend tradition with modernity.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final cards = const [
                PolicyCard(
                  title: 'Shipping',
                  points: [
                    'Orders are typically shipped within two to three days.',
                    'Customers are notified by email or text once dispatch happens.',
                    'Express deliveries can be coordinated on +91 78451 29667.',
                  ],
                ),
                PolicyCard(
                  title: 'Returns & Exchanges',
                  points: [
                    'Routine returns are currently not accepted due to small-batch production.',
                    'Damaged items should be reported within 2 days with an unboxing video.',
                    'Eligible exchanges can be initiated within 7 days.',
                  ],
                ),
                PolicyCard(
                  title: 'Privacy',
                  points: [
                    'The store collects name, email, phone and address details for order processing.',
                    'Payments are handled securely through third-party gateways.',
                    'Cookies and browsing information are used to improve customer experience.',
                  ],
                ),
                PolicyCard(
                  title: 'Terms',
                  points: [
                    'Pricing appears on product pages and may change without prior notice.',
                    'Domestic and international shipping are both supported by policy.',
                    'Store credit may be offered where appropriate for approved issues.',
                  ],
                ),
              ];
              return _CardWrap(
                maxWidth: constraints.maxWidth,
                childWidth: constraints.maxWidth < 860
                    ? constraints.maxWidth
                    : (constraints.maxWidth - 24) / 2,
                children: cards,
              );
            },
          ),
        ],
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.watch(context);
    final featured = controller.featuredProducts(count: 3);

    return StoreShell(
      currentPath: '/about',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassPanel(
            padding: const EdgeInsets.all(24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stacked = constraints.maxWidth < 1080;
                final story = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const InfoPill(label: 'Our Story'),
                    const SizedBox(height: 16),
                    Text(
                      'Tradition in fabric, ease in styling.',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'TeJenn brings together graceful sarees, thoughtful textures and modern blouse options for wardrobes that move from quiet mornings to festive evenings with ease.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'The collections are shaped around occasion, comfort and finish, with direct support available for order help, express delivery queries and post-purchase guidance.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                );
                final gallery = _ThreeImageStrip(products: featured);

                if (stacked) {
                  return Column(
                    children: [story, const SizedBox(height: 20), gallery],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 4, child: story),
                    const SizedBox(width: 24),
                    Expanded(flex: 5, child: gallery),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          GlassPanel(
            padding: const EdgeInsets.all(24),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return _CardWrap(
                  maxWidth: constraints.maxWidth,
                  childWidth: constraints.maxWidth < 860
                      ? constraints.maxWidth
                      : (constraints.maxWidth - 24) / 2,
                  children: const [
                    _InfoCard(
                      title: 'Curated Fabrics',
                      body:
                          'From mul cotton and khadi to space silk and Banarasi silk, the collection is built around texture, drape and occasion.',
                    ),
                    _InfoCard(
                      title: 'Blouse Options',
                      body:
                          'Selected pieces include multiple blouse routes, from unstitched options to stitched and Aariwork finishes.',
                    ),
                    _InfoCard(
                      title: 'Direct Support',
                      body:
                          'Customers can connect directly for dispatch questions, urgent delivery requests and exchange-related guidance.',
                    ),
                    _InfoCard(
                      title: 'Thoughtful Service',
                      body:
                          'Shipping, tracking and support details are visible throughout the site so the shopping experience feels clear and reassuring.',
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class JournalPage extends StatelessWidget {
  const JournalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.watch(context);
    final daily =
        controller.collectionProducts('daily-office-wear').firstOrNull ??
        controller.featuredProducts().first;
    final wedding =
        controller.collectionProducts('wedding-guest-wear').firstOrNull ??
        controller.featuredProducts().elementAt(1);
    final occasion =
        controller.collectionProducts('occasions').firstOrNull ??
        controller.featuredProducts().elementAt(2);

    return StoreShell(
      currentPath: '/journal',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassPanel(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  eyebrow: 'Journal',
                  title: 'Style notes from the TeJenn wardrobe.',
                  subtitle:
                      'Use these edits to move through the collection by feeling, event and styling mood rather than only by product list.',
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return _CardWrap(
                      maxWidth: constraints.maxWidth,
                      childWidth: constraints.maxWidth < 860
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 24) / 2,
                      children: [
                        _StoryFeatureCard(
                          title: 'The soft weekday drape',
                          body:
                              'Breathable weaves, lighter textures and grounded color stories shape an easy weekday wardrobe without losing polish.',
                          image: daily.heroImage,
                          ctaLabel: 'Shop Daily Wear',
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed('/collections/daily-office-wear'),
                        ),
                        _StoryFeatureCard(
                          title: 'Wedding guest glow',
                          body:
                              'Think richer shine, stronger borders and festive silk stories that feel elevated without overpowering the occasion.',
                          image: wedding.heroImage,
                          ctaLabel: 'Shop Wedding Guest Wear',
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed('/collections/wedding-guest-wear'),
                        ),
                        _StoryFeatureCard(
                          title: 'Evening occasion dressing',
                          body:
                              'Statement drapes with playful color, texture and movement help define the after-dark side of the collection.',
                          image: occasion.heroImage,
                          ctaLabel: 'Shop Occasion Wear',
                          onTap: () => Navigator.of(
                            context,
                          ).pushNamed('/collections/occasions'),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          GlassPanel(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader(
                  eyebrow: 'Editors’ Picks',
                  title: 'Pieces worth opening next.',
                  subtitle:
                      'A few handpicked drapes from across the current collection for customers who want a quicker path into standout pieces.',
                ),
                const SizedBox(height: 18),
                ResponsiveProductGrid(
                  products:
                      [
                            daily,
                            wedding,
                            occasion,
                            ...controller.featuredProducts(count: 6),
                          ]
                          .fold<List<TejennProduct>>(<TejennProduct>[], (
                            items,
                            product,
                          ) {
                            if (items.every(
                              (item) => item.handle != product.handle,
                            )) {
                              items.add(product);
                            }
                            return items;
                          })
                          .take(6)
                          .toList(),
                  onView: (product) => Navigator.of(
                    context,
                  ).pushNamed('/product/${product.handle}'),
                  onAdd: (product) {
                    controller.addToCart(product);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${product.title} added to bag.')),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ResponsiveProductGrid extends StatelessWidget {
  const ResponsiveProductGrid({
    super.key,
    required this.products,
    required this.onView,
    required this.onAdd,
  });

  final List<TejennProduct> products;
  final ValueChanged<TejennProduct> onView;
  final ValueChanged<TejennProduct> onAdd;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth >= 1240
            ? 3
            : constraints.maxWidth >= 760
            ? 2
            : 1;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: crossAxisCount == 1 ? 0.88 : 0.8,
          ),
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductTile(
              product: product,
              onView: () => onView(product),
              onAdd: () => onAdd(product),
            );
          },
        );
      },
    );
  }
}

class _HomeHero extends StatelessWidget {
  const _HomeHero({
    required this.heroProduct,
    required this.secondaryProducts,
    required this.carouselProducts,
  });

  final TejennProduct heroProduct;
  final List<TejennProduct> secondaryProducts;
  final List<TejennProduct> carouselProducts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassPanel(
      padding: const EdgeInsets.all(24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked = constraints.maxWidth < 1080;
          final left = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 150,
                child: Image.asset(
                  'assets/images/tejenn_logo.png',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: const [
                  InfoPill(label: 'Premium Sarees'),
                  InfoPill(label: 'Festive Drapes'),
                  InfoPill(label: 'Wedding Guest Edits'),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Drapes for workdays, wedding lights and everything in between.',
                style: theme.textTheme.displayLarge?.copyWith(
                  fontSize: stacked ? 54 : 74,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Discover premium sarees, elegant blouse options and occasion-led styling from TeJenn. Move through the collection by mood, event and texture with a calmer, more immersive shopping experience.',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton(
                    onPressed: () => Navigator.of(context).pushNamed('/shop'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF18142C),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 18,
                      ),
                    ),
                    child: const Text('Start Shopping'),
                  ),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pushNamed('/track'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 18,
                      ),
                    ),
                    child: const Text('Track An Order'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  StatCard(
                    value: '49',
                    label: 'Pieces in the current collection',
                  ),
                  StatCard(value: '3', label: 'Signature shopping sessions'),
                  StatCard(
                    value: 'Rs. 5000',
                    label: 'Complimentary shipping threshold',
                  ),
                ],
              ),
            ],
          );
          final right = GlassPanel(
            padding: const EdgeInsets.all(18),
            gradient: const LinearGradient(
              colors: [Color(0xEEFFFFFF), Color(0xFFE8FFFC)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            child: SizedBox(
              height: stacked ? 540 : 620,
              child: Column(
                children: [
                  Expanded(child: _RunwayCarousel(products: carouselProducts)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final product in secondaryProducts.take(2)) ...[
                        Expanded(
                          child: _MiniHeroTile(
                            product: product,
                            title: product.primaryCollectionLabel,
                          ),
                        ),
                        if (product != secondaryProducts.take(2).last)
                          const SizedBox(width: 12),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          );

          if (stacked) {
            return Column(children: [left, const SizedBox(height: 20), right]);
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 5, child: left),
              const SizedBox(width: 24),
              Expanded(flex: 4, child: right),
            ],
          );
        },
      ),
    );
  }
}

class _RunwayCarousel extends StatefulWidget {
  const _RunwayCarousel({required this.products});

  final List<TejennProduct> products;

  @override
  State<_RunwayCarousel> createState() => _RunwayCarouselState();
}

class _RunwayCarouselState extends State<_RunwayCarousel> {
  late final PageController _pageController;
  Timer? _timer;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 1);
    if (widget.products.length > 1) {
      _timer = Timer.periodic(const Duration(seconds: 4), (_) {
        if (!mounted) {
          return;
        }
        final next = (_currentPage + 1) % widget.products.length;
        _pageController.animateToPage(
          next,
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic,
        );
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.products.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) {
              final product = widget.products[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  product.heroImage.isEmpty
                      ? const ColoredBox(color: Color(0xFFF3EDF8))
                      : Image.network(
                          product.heroImage,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const ColoredBox(
                              color: Color(0xFFF3EDF8),
                              child: Center(child: Icon(Icons.image_outlined)),
                            );
                          },
                        ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            const Color(0xFF18142C).withValues(alpha: 0.1),
                            const Color(0xFF18142C).withValues(alpha: 0.48),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.0, 0.55, 1.0],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Positioned(
          left: 14,
          right: 14,
          bottom: 14,
          child: GlassPanel(
            padding: const EdgeInsets.all(14),
            blur: 14,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Featured this week',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.products[_currentPage].title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.products[_currentPage].priceLabel,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var index = 0; index < widget.products.length; index++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: index == _currentPage ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: index == _currentPage
                              ? const Color(0xFF18142C)
                              : const Color(0xFF18142C).withValues(alpha: 0.22),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniHeroTile extends StatelessWidget {
  const _MiniHeroTile({required this.product, required this.title});

  final TejennProduct product;
  final String title;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 132,
        child: Stack(
          children: [
            Positioned.fill(
              child: product.heroImage.isEmpty
                  ? const ColoredBox(color: Color(0xFFF3EDF8))
                  : Image.network(
                      product.heroImage,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const ColoredBox(color: Color(0xFFF3EDF8));
                      },
                    ),
            ),
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: GlassPanel(
                padding: const EdgeInsets.all(10),
                blur: 12,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 2),
                    Text(
                      product.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThreeImageStrip extends StatelessWidget {
  const _ThreeImageStrip({required this.products});

  final List<TejennProduct> products;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 420,
      child: Row(
        children: [
          for (var index = 0; index < products.length; index++) ...[
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: products[index].heroImage.isEmpty
                    ? const ColoredBox(color: Color(0xFFF2EDF8))
                    : Image.network(
                        products[index].heroImage,
                        fit: BoxFit.cover,
                        height: double.infinity,
                        errorBuilder: (context, error, stackTrace) {
                          return const ColoredBox(color: Color(0xFFF2EDF8));
                        },
                      ),
              ),
            ),
            if (index != products.length - 1) const SizedBox(width: 12),
          ],
        ],
      ),
    );
  }
}

class _StoryFeatureCard extends StatelessWidget {
  const _StoryFeatureCard({
    required this.title,
    required this.body,
    required this.image,
    required this.ctaLabel,
    required this.onTap,
  });

  final String title;
  final String body;
  final String image;
  final String ctaLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      blur: 14,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final boundedHeight = constraints.maxHeight.isFinite;
          final imageHeight = boundedHeight
              ? (constraints.maxHeight * 0.46).clamp(160.0, 210.0).toDouble()
              : 220.0;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: imageHeight,
                width: double.infinity,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: image.isEmpty
                      ? const ColoredBox(color: Color(0xFFF2EDF8))
                      : Image.network(
                          image,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (context, error, stackTrace) {
                            return const ColoredBox(color: Color(0xFFF2EDF8));
                          },
                        ),
                ),
              ),
              const SizedBox(height: 14),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                body,
                maxLines: boundedHeight ? 4 : null,
                overflow: boundedHeight ? TextOverflow.ellipsis : null,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (boundedHeight) const Spacer(),
              const SizedBox(height: 10),
              TextButton(onPressed: onTap, child: Text(ctaLabel)),
            ],
          );
        },
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(18),
      blur: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _CardWrap extends StatelessWidget {
  const _CardWrap({
    required this.maxWidth,
    required this.childWidth,
    required this.children,
  });

  final double maxWidth;
  final double childWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (maxWidth < 860) {
      return Column(
        children: [
          for (final child in children) ...[child, const SizedBox(height: 14)],
        ],
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        for (final child in children)
          SizedBox(width: childWidth, height: 360, child: child),
      ],
    );
  }
}

class _CartLineItem extends StatelessWidget {
  const _CartLineItem({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.read(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withValues(alpha: 0.62),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              width: 86,
              height: 108,
              child: item.product.heroImage.isEmpty
                  ? const ColoredBox(color: Color(0xFFF2EDF8))
                  : Image.network(
                      item.product.heroImage,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const ColoredBox(
                          color: Color(0xFFF2EDF8),
                          child: Icon(Icons.image_outlined),
                        );
                      },
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  item.variant.title,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Text(
                  currencyFormatter.format(item.lineTotal),
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
          Column(
            children: [
              QuantityButton(
                icon: Icons.add_rounded,
                onPressed: () =>
                    controller.updateQuantity(item, item.quantity + 1),
              ),
              Text(
                '${item.quantity}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              QuantityButton(
                icon: Icons.remove_rounded,
                onPressed: () =>
                    controller.updateQuantity(item, item.quantity - 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CheckoutField extends StatelessWidget {
  const _CheckoutField({
    required this.controller,
    required this.label,
    required this.icon,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: (value) =>
          value == null || value.trim().isEmpty ? 'Required' : null,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    );
  }
}

class _PaymentOptionCard extends StatelessWidget {
  const _PaymentOptionCard({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 210,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: selected
              ? const Color(0xFFEFFBFB)
              : Colors.white.withValues(alpha: 0.62),
          border: Border.all(
            color: selected
                ? const Color(0xFF0F9FA1)
                : const Color(0xFF1C1632).withValues(alpha: 0.08),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(method.label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(method.caption, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          children: [
            Text(title, style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 12),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

String _sessionSubtitle(String key) {
  switch (key) {
    case 'daily-office-wear':
      return 'Light, easy drapes and practical silhouettes for repeat wear.';
    case 'occasions':
      return 'More expressive edits for parties, festive dinners and standout evenings.';
    case 'wedding-guest-wear':
      return 'Elevated silks and embellished looks for ceremonial dressing.';
    default:
      return 'Curated TeJenn picks.';
  }
}

extension _IterableX<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
