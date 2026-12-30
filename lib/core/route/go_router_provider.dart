import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:yumly/core/route/screenNames.dart';
import 'package:yumly/features/cart/screens/add_address_screen.dart';
import 'package:yumly/features/profile/screens/profile_screen.dart';
import 'package:yumly/features/tabs/screens/restaurant_list_screen.dart';
import 'package:yumly/features/cart/screens/addresses_screen.dart';
import 'package:yumly/features/cart/screens/cart_screen.dart';
import 'package:yumly/features/cart/screens/coupons_screen.dart';
import 'package:yumly/features/cart/screens/order_success_screen.dart';
import 'package:yumly/features/tabs/screens/dashboard_screen.dart';
import 'package:yumly/features/tabs/screens/dineout_screen.dart';
import 'package:yumly/features/tabs/screens/favourites_screen.dart';
import 'package:yumly/features/tabs/screens/reorder_screen.dart';
import '../../features/auth/presentation/providers/auth_session_provider.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/navigation/screens/custom_tab_screen.dart';

import '../../features/products/screens/categories_screen.dart';
import '../../features/products/screens/restaurant_detail_screen.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.read(authSessionProvider);

  return GoRouter(
    initialLocation: ScreenNames.SPLASH,
    refreshListenable: session,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isSplash = location == ScreenNames.SPLASH;
      final isAuthRoute =
          location == ScreenNames.LOGIN ||
          location == ScreenNames.SIGN_UP ||
          location == ScreenNames.FORGOT_PASSWORD;

      if (!session.isReady) {
        return isSplash ? null : ScreenNames.SPLASH;
      }

      if (isSplash) return null;

      if (!session.isLoggedIn && !isAuthRoute) {
        return ScreenNames.LOGIN;
      }

      if (session.isLoggedIn && isAuthRoute) {
        return ScreenNames.BOTTOM_TABS;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: ScreenNames.SPLASH,
        name: ScreenNames.SPLASH,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: ScreenNames.LOGIN,
        name: ScreenNames.LOGIN,
        builder: (context, state) => LoginScreen(),
      ),
      GoRoute(
        path: ScreenNames.SIGN_UP,
        name: ScreenNames.SIGN_UP,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: ScreenNames.FORGOT_PASSWORD,
        name: ScreenNames.FORGOT_PASSWORD,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: ScreenNames.DASHBOARD,
        name: ScreenNames.DASHBOARD,
        builder: (context, state) => DashboardScreen(),
      ),
      GoRoute(
        path: ScreenNames.CATEGORIES,
        name: ScreenNames.CATEGORIES,
        builder: (context, state) => CategoriesScreen(),
      ),
      GoRoute(
        path: ScreenNames.BOTTOM_TABS,
        builder: (context, state) => const MainTabScreen(),
        routes: [
          GoRoute(
            path: ScreenNames.DASHBOARD,
            builder: (_, __) => DashboardScreen(),
          ),
          GoRoute(
            path: ScreenNames.FAVOURITES,
            name: ScreenNames.FAVOURITES,
            builder: (_, __) => FavoritesScreen(),
          ),
          GoRoute(
            path: ScreenNames.DINEOUT,
            name: ScreenNames.DINEOUT,
            builder: (_, __) => DineOutScreen(),
          ),
          GoRoute(
            path: ScreenNames.REORDER,
            name: ScreenNames.REORDER,
            builder: (_, __) => ReorderScreen(),
          ),
        ],
      ),

      GoRoute(
        path: ScreenNames.CATEGORIES,
        builder: (_, __) => const CategoriesScreen(),
      ),
      GoRoute(
        path: ScreenNames.RESTAURANT_DETAIL,
        name: ScreenNames.RESTAURANT_DETAIL,
        builder: (context, state) {
          final raw = state.extra;
          final Map<String, dynamic> data = switch (raw) {
            final Map<String, dynamic> m => m,
            final Map m => Map<String, dynamic>.from(m),
            _ => <String, dynamic>{},
          };
          if (data.isEmpty) {
            return Scaffold(
              appBar: AppBar(title: const Text('Restaurant')),
              body: const Center(
                child: Text('Restaurant information is missing.'),
              ),
            );
          }
          return RestaurantDetailScreen(restaurant: data);
        },
      ),
      GoRoute(
        path: ScreenNames.CART,
        name: ScreenNames.CART,
        builder: (context, state) {
          return CartScreen();
        },
      ),
      GoRoute(
        path: ScreenNames.COUPONS,
        name: ScreenNames.COUPONS,
        builder: (context, state) => const CouponsScreen(),
      ),
      GoRoute(
        path: ScreenNames.ADDRESSES,
        name: ScreenNames.ADDRESSES,
        builder: (context, state) => const AddressesScreen(),
      ),
      GoRoute(
        path: ScreenNames.ADD_ADDRESS,
        name: ScreenNames.ADD_ADDRESS,
        builder: (context, state) => const AddAddressScreen(),
      ),
      GoRoute(
        path: ScreenNames.ORDER_SUCCESS,
        name: ScreenNames.ORDER_SUCCESS,
        builder: (context, state) {
          final raw = state.extra;
          final Map<String, dynamic> orderData = switch (raw) {
            final Map<String, dynamic> m => m,
            final Map m => Map<String, dynamic>.from(m),
            _ => <String, dynamic>{},
          };
          return OrderSuccessScreen(orderData: orderData);
        },
      ),
      GoRoute(
        path: ScreenNames.PROFILE,
        name: ScreenNames.PROFILE,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: ScreenNames.RESTAURANT_LIST,
        name: ScreenNames.RESTAURANT_LIST,
        builder: (context, state) {
          final raw = state.extra;
          final data = raw is Map ? Map<String, dynamic>.from(raw) : {};
          final title = (data['title'] ?? 'Restaurants').toString();
          final items = <Map<String, dynamic>>[];
          final rawItems = data['items'];
          if (rawItems is List) {
            for (final entry in rawItems) {
              if (entry is Map) items.add(Map<String, dynamic>.from(entry));
            }
          }
          return RestaurantListScreen(title: title, restaurants: items);
        },
      ),
    ],
  );
});
