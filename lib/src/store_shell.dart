import 'package:flutter/material.dart';

import 'store_scope.dart';
import 'store_widgets.dart';

class StoreShell extends StatelessWidget {
  const StoreShell({super.key, required this.currentPath, required this.child});

  final String currentPath;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: AuroraBackdrop()),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _AnnouncementBar(),
                      const SizedBox(height: 14),
                      _StoreNav(currentPath: currentPath),
                      const SizedBox(height: 24),
                      child,
                      const SizedBox(height: 24),
                      const _StoreFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AnnouncementBar extends StatelessWidget {
  const _AnnouncementBar();

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      blur: 14,
      gradient: const LinearGradient(
        colors: [Color(0xFFF7EFD9), Color(0xFFEAFBFA)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runSpacing: 8,
        spacing: 12,
        children: const [
          _AnnouncementText('Free shipping above Rs. 5000'),
          _AnnouncementText('Express delivery support on +91 78451 29667'),
          _AnnouncementText('First order welcome offer available'),
        ],
      ),
    );
  }
}

class _AnnouncementText extends StatelessWidget {
  const _AnnouncementText(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: const Color(0xFF352F4C),
      ),
    );
  }
}

class _StoreNav extends StatelessWidget {
  const _StoreNav({required this.currentPath});

  final String currentPath;

  bool _isActive(String route) {
    if (route == '/') {
      return currentPath == '/';
    }
    return currentPath.startsWith(route);
  }

  @override
  Widget build(BuildContext context) {
    final controller = StoreScope.watch(context);
    final items = <({String label, String route})>[
      (label: 'Home', route: '/'),
      (label: 'Shop', route: '/shop'),
      (label: 'Journal', route: '/journal'),
      (label: 'About', route: '/about'),
      (label: 'Track', route: '/track'),
      (label: 'Contact', route: '/contact'),
      (label: 'Cart', route: '/cart'),
    ];

    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 1080;
          final navButtons = items
              .map(
                (item) => TextButton(
                  onPressed: () => _open(context, item.route),
                  style: TextButton.styleFrom(
                    foregroundColor: _isActive(item.route)
                        ? const Color(0xFF0F6A6A)
                        : const Color(0xFF352F4C),
                    textStyle: Theme.of(context).textTheme.labelLarge,
                  ),
                  child: Text(item.label),
                ),
              )
              .toList();

          final actions = Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: Colors.white.withValues(alpha: 0.62),
                ),
                child: Text(
                  '${controller.cart.length} item(s) in bag',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              FilledButton(
                onPressed: () => _open(context, '/shop'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF18142C),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Explore Collection'),
              ),
            ],
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BrandLockup(onTap: () => _open(context, '/')),
                const SizedBox(height: 14),
                Wrap(spacing: 8, runSpacing: 8, children: navButtons),
                const SizedBox(height: 12),
                actions,
              ],
            );
          }

          return Row(
            children: [
              _BrandLockup(onTap: () => _open(context, '/')),
              const Spacer(),
              Wrap(spacing: 2, children: navButtons),
              const SizedBox(width: 12),
              actions,
            ],
          );
        },
      ),
    );
  }

  void _open(BuildContext context, String route) {
    if (currentPath == route) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(route);
  }
}

class _BrandLockup extends StatelessWidget {
  const _BrandLockup({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Container(
              width: 78,
              height: 56,
              color: Colors.white.withValues(alpha: 0.72),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Image.asset(
                'assets/images/tejenn_logo.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TeJenn',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.2,
                ),
              ),
              Text(
                'The Label',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(letterSpacing: 0.8),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StoreFooter extends StatelessWidget {
  const _StoreFooter();

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 960;
          final left = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 110,
                    child: Image.asset(
                      'assets/images/tejenn_logo.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'TeJenn',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Premium sarees, graceful occasion wear and elegant blouse options shaped for modern celebrations.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 14),
              const Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  InfoPill(label: 'Festive Edit'),
                  InfoPill(label: 'Wedding Guest Wear'),
                  InfoPill(label: 'Daily Office Wear'),
                ],
              ),
            ],
          );
          final middle = _FooterColumn(
            title: 'Explore',
            items: const ['Shop', 'Journal', 'About', 'Track Order'],
            onTap: (label) {
              final route = switch (label) {
                'Shop' => '/shop',
                'Journal' => '/journal',
                'About' => '/about',
                'Track Order' => '/track',
                _ => '/',
              };
              Navigator.of(context).pushReplacementNamed(route);
            },
          );
          final right = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Contact', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              Text(
                '+91 78451 29667',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                'tejenn@tejenn.in',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Text(
                'tejennthelabel@gmail.com',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Orders usually dispatch in two to three days. Reach out for express delivery assistance.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                left,
                const SizedBox(height: 18),
                middle,
                const SizedBox(height: 18),
                right,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 4, child: left),
              const SizedBox(width: 24),
              Expanded(flex: 2, child: middle),
              const SizedBox(width: 24),
              Expanded(flex: 3, child: right),
            ],
          );
        },
      ),
    );
  }
}

class _FooterColumn extends StatelessWidget {
  const _FooterColumn({
    required this.title,
    required this.items,
    required this.onTap,
  });

  final String title;
  final List<String> items;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        for (final item in items)
          TextButton(
            onPressed: () => onTap(item),
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            child: Text(item),
          ),
      ],
    );
  }
}
