import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import 'store_controller.dart';
import 'store_models.dart';

class AuroraBackdrop extends StatefulWidget {
  const AuroraBackdrop({super.key});

  @override
  State<AuroraBackdrop> createState() => _AuroraBackdropState();
}

class _AuroraBackdropState extends State<AuroraBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 28),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final angle = _controller.value * math.pi * 2;
        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF8F1E7), Color(0xFFF6F3FF), Color(0xFFF2FFFA)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              _Orb(
                alignment: Alignment(
                  -0.95 + (0.06 * math.sin(angle)),
                  -0.82 + (0.05 * math.cos(angle * 0.8)),
                ),
                color: const Color(0xFFF28F73),
                size: 380,
              ),
              _Orb(
                alignment: Alignment(
                  0.88 + (0.05 * math.cos(angle * 0.9)),
                  -0.52 + (0.06 * math.sin(angle)),
                ),
                color: const Color(0xFF0F9FA1),
                size: 360,
              ),
              _Orb(
                alignment: Alignment(
                  -0.1 + (0.08 * math.cos(angle * 0.75)),
                  0.92 + (0.04 * math.sin(angle * 1.2)),
                ),
                color: const Color(0xFFF1C46E),
                size: 460,
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _BackdropGridPainter(progress: _controller.value),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({
    required this.alignment,
    required this.color,
    required this.size,
  });

  final Alignment alignment;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: IgnorePointer(
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 90, sigmaY: 90),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: 0.28),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackdropGridPainter extends CustomPainter {
  _BackdropGridPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF18142C).withValues(alpha: 0.035)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final verticalCount = 7;
    final horizontalCount = 6;

    for (var i = 0; i < verticalCount; i++) {
      final x = (size.width / (verticalCount - 1)) * i;
      final path = Path()..moveTo(x, 0);
      path.quadraticBezierTo(
        x + 24 * math.sin((progress * math.pi * 2) + i),
        size.height * 0.45,
        x - 16 * math.cos((progress * math.pi * 2) + i),
        size.height,
      );
      canvas.drawPath(path, paint);
    }

    for (var i = 0; i < horizontalCount; i++) {
      final y = (size.height / (horizontalCount - 1)) * i;
      final path = Path()..moveTo(0, y);
      path.quadraticBezierTo(
        size.width * 0.45,
        y + 14 * math.cos((progress * math.pi * 2) + i),
        size.width,
        y - 10 * math.sin((progress * math.pi * 2) + i),
      );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropGridPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.gradient,
    this.blur = 18,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  final double blur;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient:
                gradient ??
                LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.74),
                    Colors.white.withValues(alpha: 0.38),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1C1632).withValues(alpha: 0.08),
                blurRadius: 30,
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow.toUpperCase(),
          style: theme.textTheme.labelLarge?.copyWith(
            letterSpacing: 1.5,
            color: const Color(0xFF0F6A6A),
          ),
        ),
        const SizedBox(height: 8),
        Text(title, style: theme.textTheme.displayMedium),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Text(subtitle, style: theme.textTheme.bodyLarge),
        ),
      ],
    );
  }
}

class InfoPill extends StatelessWidget {
  const InfoPill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.white.withValues(alpha: 0.62),
      ),
      child: Text(label, style: Theme.of(context).textTheme.bodySmall),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(18),
      blur: 12,
      child: SizedBox(
        width: 220,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.displaySmall?.copyWith(fontSize: 34),
            ),
            const SizedBox(height: 6),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class SessionCard extends StatelessWidget {
  const SessionCard({
    super.key,
    required this.title,
    required this.productCount,
    required this.image,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final int productCount;
  final String image;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: GlassPanel(
        padding: const EdgeInsets.all(18),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final boundedHeight = constraints.maxHeight.isFinite;
            final imageHeight = boundedHeight
                ? (constraints.maxHeight * 0.5).clamp(160.0, 220.0).toDouble()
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
                        ? const ColoredBox(color: Color(0xFFF3EDF8))
                        : Image.network(
                            image,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            errorBuilder: (context, error, stackTrace) {
                              return const ColoredBox(
                                color: Color(0xFFF3EDF8),
                                child: Center(
                                  child: Icon(Icons.image_outlined),
                                ),
                              );
                            },
                          ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                if (boundedHeight) const Spacer(),
                const SizedBox(height: 10),
                Text(
                  '$productCount products',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: const Color(0xFF0F6A6A),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class ProductTile extends StatefulWidget {
  const ProductTile({
    super.key,
    required this.product,
    required this.onView,
    required this.onAdd,
  });

  final TejennProduct product;
  final VoidCallback onView;
  final VoidCallback onAdd;

  @override
  State<ProductTile> createState() => _ProductTileState();
}

class _ProductTileState extends State<ProductTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.01 : 1,
        duration: const Duration(milliseconds: 180),
        child: GlassPanel(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: widget.product.heroImage.isEmpty
                            ? const ColoredBox(color: Color(0xFFF1EDF7))
                            : Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.network(
                                    widget.product.heroImage,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const ColoredBox(
                                        color: Color(0xFFF1EDF7),
                                        child: Center(
                                          child: Icon(Icons.image_outlined),
                                        ),
                                      );
                                    },
                                  ),
                                  if (widget
                                          .product
                                          .secondaryImage
                                          .isNotEmpty &&
                                      widget.product.secondaryImage !=
                                          widget.product.heroImage)
                                    AnimatedOpacity(
                                      opacity: _hovered ? 1 : 0,
                                      duration: const Duration(
                                        milliseconds: 260,
                                      ),
                                      child: Image.network(
                                        widget.product.secondaryImage,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                              return const SizedBox.shrink();
                                            },
                                      ),
                                    ),
                                ],
                              ),
                      ),
                    ),
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                        child: Text(
                          widget.product.primaryCollectionLabel,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: const Color(0xFF0F6A6A)),
                        ),
                      ),
                    ),
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 220),
                      left: 12,
                      right: 12,
                      bottom: _hovered ? 12 : -74,
                      child: GlassPanel(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        blur: 14,
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.product.priceLabel,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w900),
                              ),
                            ),
                            FilledButton.tonal(
                              onPressed: widget.onView,
                              child: const Text('Quick View'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.product.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                widget.product.previewLine,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.product.priceLabel,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  FilledButton.tonal(
                    onPressed: widget.onAdd,
                    child: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: widget.onView,
                child: const Text('View product'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CartSummaryCard extends StatelessWidget {
  const CartSummaryCard({
    super.key,
    required this.subtotal,
    required this.shippingFee,
    required this.ctaLabel,
    required this.onPressed,
  });

  final int subtotal;
  final int shippingFee;
  final String ctaLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final unlock = math.max(freeShippingThreshold - subtotal, 0);
    final progress = (subtotal / freeShippingThreshold).clamp(0, 1).toDouble();
    return GlassPanel(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Order summary',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            borderRadius: BorderRadius.circular(999),
            backgroundColor: const Color(0xFF0F9FA1).withValues(alpha: 0.12),
            color: const Color(0xFF0F9FA1),
          ),
          const SizedBox(height: 8),
          Text(
            unlock == 0
                ? 'Free shipping unlocked.'
                : 'Add ${currencyFormatter.format(unlock)} more to unlock free shipping.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          _PriceLine(
            label: 'Subtotal',
            value: currencyFormatter.format(subtotal),
          ),
          _PriceLine(
            label: 'Shipping',
            value: shippingFee == 0
                ? 'Free'
                : currencyFormatter.format(shippingFee),
          ),
          const Divider(height: 24),
          _PriceLine(
            label: 'Total',
            value: currencyFormatter.format(subtotal + shippingFee),
            emphasis: true,
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
              backgroundColor: const Color(0xFF18142C),
              foregroundColor: Colors.white,
            ),
            child: Text(ctaLabel),
          ),
        ],
      ),
    );
  }
}

class MessageCard extends StatelessWidget {
  const MessageCard({super.key, required this.message});

  final OrderMessage message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withValues(alpha: 0.64),
        border: Border.all(
          color: const Color(0xFF1A1630).withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0F9FA1).withValues(alpha: 0.12),
            ),
            child: Icon(
              message.channel == 'Email'
                  ? Icons.mail_outline_rounded
                  : message.channel == 'SMS'
                  ? Icons.sms_outlined
                  : Icons.local_shipping_outlined,
              color: const Color(0xFF0F9FA1),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        message.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    InfoPill(label: message.channel),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  message.body,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TrackingTile extends StatelessWidget {
  const TrackingTile({super.key, required this.stage, required this.active});

  final TrackingStage stage;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? const Color(0xFF0F9FA1) : const Color(0xFF9793AC);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.white.withValues(alpha: 0.62),
        border: Border.all(color: color.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          Icon(
            active
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            color: color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stage.label,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  stage.description,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QuantityButton extends StatelessWidget {
  const QuantityButton({
    super.key,
    required this.icon,
    required this.onPressed,
  });

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.62),
      ),
    );
  }
}

class PolicyCard extends StatelessWidget {
  const PolicyCard({super.key, required this.title, required this.points});

  final String title;
  final List<String> points;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(18),
      blur: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          for (final point in points) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Icon(
                    Icons.fiber_manual_record_rounded,
                    size: 10,
                    color: Color(0xFF0F9FA1),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    point,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({
    required this.label,
    required this.value,
    this.emphasis = false,
  });

  final String label;
  final String value;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final style = emphasis
        ? Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)
        : Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
