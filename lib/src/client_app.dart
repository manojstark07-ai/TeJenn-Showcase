import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'store_controller.dart';
import 'store_pages.dart';
import 'store_scope.dart';

class TejennClientSite extends StatefulWidget {
  const TejennClientSite({super.key});

  @override
  State<TejennClientSite> createState() => _TejennClientSiteState();
}

class _TejennClientSiteState extends State<TejennClientSite> {
  late final Future<StoreController> _controllerFuture = StoreController.load();

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = GoogleFonts.manropeTextTheme();
    final headingTheme = GoogleFonts.cormorantGaramondTextTheme(baseTextTheme);

    return FutureBuilder<StoreController>(
      future: _controllerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: Text(
                  'Unable to load TeJenn right now.',
                  style: baseTextTheme.titleLarge,
                ),
              ),
            ),
          );
        }

        return StoreScope(
          controller: snapshot.data!,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'TeJenn',
            theme: ThemeData(
              useMaterial3: true,
              scaffoldBackgroundColor: Colors.transparent,
              colorScheme:
                  ColorScheme.fromSeed(
                    seedColor: const Color(0xFF0F9FA1),
                    brightness: Brightness.light,
                  ).copyWith(
                    primary: const Color(0xFF0F9FA1),
                    secondary: const Color(0xFFF28F73),
                    tertiary: const Color(0xFF3A2E62),
                    surface: Colors.white,
                    onSurface: const Color(0xFF18142C),
                  ),
              textTheme: baseTextTheme.copyWith(
                displayLarge: headingTheme.displayLarge?.copyWith(
                  fontSize: 78,
                  fontWeight: FontWeight.w600,
                  height: 0.96,
                  letterSpacing: -1.6,
                  color: const Color(0xFF18142C),
                ),
                displayMedium: headingTheme.displayMedium?.copyWith(
                  fontSize: 46,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.8,
                  color: const Color(0xFF18142C),
                ),
                displaySmall: headingTheme.displaySmall?.copyWith(
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF18142C),
                ),
                headlineSmall: headingTheme.headlineSmall?.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF18142C),
                ),
                titleLarge: baseTextTheme.titleLarge?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF18142C),
                ),
                titleMedium: baseTextTheme.titleMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF18142C),
                ),
                bodyLarge: baseTextTheme.bodyLarge?.copyWith(
                  fontSize: 16,
                  height: 1.65,
                  color: const Color(0xFF453F59),
                ),
                bodyMedium: baseTextTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  height: 1.6,
                  color: const Color(0xFF514C65),
                ),
                labelLarge: baseTextTheme.labelLarge?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.72),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: const Color(0xFF1D1834).withValues(alpha: 0.08),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide(
                    color: const Color(0xFF1D1834).withValues(alpha: 0.08),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(
                    color: Color(0xFF0F9FA1),
                    width: 1.4,
                  ),
                ),
              ),
            ),
            onGenerateRoute: _onGenerateRoute,
            initialRoute: '/',
          ),
        );
      },
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final routeName = settings.name ?? '/';
    final uri = Uri.parse(routeName);
    late final Widget page;

    if (uri.path == '/') {
      page = const HomePage();
    } else if (uri.path == '/shop') {
      page = const ShopPage();
    } else if (uri.path == '/cart') {
      page = const CartPage();
    } else if (uri.path == '/checkout') {
      page = const CheckoutPage();
    } else if (uri.path == '/order-success') {
      page = const OrderSuccessPage();
    } else if (uri.path == '/track') {
      page = const TrackingPage();
    } else if (uri.path == '/contact') {
      page = const ContactPage();
    } else if (uri.path == '/about') {
      page = const AboutPage();
    } else if (uri.path == '/journal') {
      page = const JournalPage();
    } else if (uri.pathSegments.length == 2 &&
        uri.pathSegments.first == 'product') {
      page = ProductPage(handle: uri.pathSegments[1]);
    } else if (uri.pathSegments.length == 2 &&
        uri.pathSegments.first == 'collections') {
      page = ShopPage(collectionSlug: uri.pathSegments[1]);
    } else {
      page = const HomePage();
    }

    return PageRouteBuilder<void>(
      settings: RouteSettings(name: routeName),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          ),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 220),
    );
  }
}
