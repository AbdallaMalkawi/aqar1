import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../aqar_auth_modern.dart';
import '../screens/aqar_home_screen.dart';
import '../screens/map_screen.dart';
import '../screens/post_screen.dart';
import '../screens/my_listings_screen.dart';
import '../screens/messages_screen.dart';
import '../screens/chat_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/property_detail_screen.dart';
import '../screens/wishlist_screen.dart';
import '../screens/filters_screen.dart';
import '../screens/support_screen.dart';
import '../screens/admin_dashboard_screen.dart';
import '../widgets/app_bottom_nav.dart';
import '../services/api_service.dart';

// ─── ROUTE CONSTANTS ─────────────────────────────────────────
abstract class AppRoutes {
  static const login      = '/login';
  static const signup     = '/signup';
  static const home       = '/home';
  static const wishlist   = '/wishlist';
  static const map        = '/map';
  static const filters    = '/filters';
  static const myListings = '/my-listings'; // ← Post tab now goes here
  static const post       = '/post';        // ← Actual post form
  static const messages   = '/messages';
  static const chat       = '/chat/:id';
  static const profile    = '/profile';
  static const property   = '/property/:id';
  static const support    = '/support';
  static const admin      = '/admin';

  static String chatPath(String id)     => '/chat/$id';
  static String propertyPath(String id) => '/property/$id';
}

// ─── ROLE GUARD ───────────────────────────────────────────────
Future<String?> _adminRedirect(BuildContext context, GoRouterState state) async {
  final role = await getUserRole();
  if (role != 'ADMIN') return AppRoutes.home;
  return null;
}

// ─── ROUTER ──────────────────────────────────────────────────
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.login,
  debugLogDiagnostics: true,
  routes: <RouteBase>[

    // ── Public routes ─────────────────────────────────────────
    GoRoute(
      path: AppRoutes.login,
      name: 'login',
      builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: AppRoutes.signup,
      name: 'signup',
      builder: (context, state) => const SignUpScreen()),
    GoRoute(
      path: '/property/:id',
      name: 'property',
      builder: (context, state) =>
          PropertyDetailScreen(id: state.pathParameters['id']!)),
    GoRoute(
      path: '/chat/:id',
      name: 'chat',
      builder: (context, state) =>
          ChatScreen(id: state.pathParameters['id']!)),
    GoRoute(
      path: AppRoutes.map,
      name: 'map',
      builder: (context, state) => MapScreen(city: state.extra as String?)),
    GoRoute(
      path: AppRoutes.filters,
      name: 'filters',
      builder: (context, state) => const FiltersScreen()),
    GoRoute(
      path: AppRoutes.support,
      name: 'support',
      builder: (context, state) => const SupportScreen()),

    // ── Post form (pushed from My Listings) ───────────────────
    GoRoute(
      path: AppRoutes.post,
      name: 'post',
      builder: (context, state) => const PostScreen()),

    // ── Admin route (role-guarded) ────────────────────────────
    GoRoute(
      path: AppRoutes.admin,
      name: 'admin',
      redirect: _adminRedirect,
      builder: (context, state) => const AdminDashboardScreen()),

    // ── Shell: tab screens with persistent bottom nav ─────────
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: AppRoutes.home,
          name: 'home',
          builder: (context, state) => const HomeScreen()),
        GoRoute(
          path: AppRoutes.wishlist,
          name: 'wishlist',
          builder: (context, state) => const WishlistScreen()),
        // ── Post tab now shows My Listings ────────────────────
        GoRoute(
          path: AppRoutes.myListings,
          name: 'my-listings',
          builder: (context, state) => const MyListingsScreen()),
        GoRoute(
          path: AppRoutes.messages,
          name: 'messages',
          builder: (context, state) => const MessagesScreen()),
        GoRoute(
          path: AppRoutes.profile,
          name: 'profile',
          builder: (context, state) => const ProfileScreen()),
      ],
    ),
  ],

  errorBuilder: (context, state) => const Scaffold(
    backgroundColor: Color(0xFF0F0F0F),
    body: Center(child: Text('Page not found',
      style: TextStyle(color: Color(0xFFF0EDE8), fontSize: 16)))),
);
