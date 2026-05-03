import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

const Color kBg        = Color(0xFF0F0F0F);
const Color kSurface   = Color(0xFF1A1A1A);
const Color kDarkRed   = Color(0xFF8B1A1A);
const Color kDarkRedDk = Color(0xFF6B1010);
const Color kTextMuted = Color(0xFF6B6560);
const Color kFieldBord = Color(0x14FFFFFF);

class AppShell extends StatelessWidget {
  final Widget child;
  const AppShell({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/home'))        return 0;
    if (location.startsWith('/wishlist'))    return 1;
    if (location.startsWith('/my-listings')) return 2;
    if (location.startsWith('/messages'))    return 3;
    if (location.startsWith('/profile'))     return 4;
    return 0;
  }

  void _onTap(BuildContext context, int index) {
    switch (index) {
      case 0: context.go('/home');        break;
      case 1: context.go('/wishlist');    break;
      case 2: context.go('/my-listings'); break;
      case 3: context.go('/messages');    break;
      case 4: context.go('/profile');     break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: child,
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex(context),
        onTap: (i) => _onTap(context, i),
      ),
    );
  }
}

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const AppBottomNav({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        border: Border(top: BorderSide(color: kFieldBord)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4),
          blurRadius: 20, offset: const Offset(0, -4))]),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(children: [
            _NavItem(icon: Icons.explore_rounded,        label: 'Explore',  index: 0, current: currentIndex, onTap: onTap),
            _NavItem(icon: Icons.favorite_border_rounded, label: 'Wishlist', index: 1, current: currentIndex, onTap: onTap),
            _NavPostButton(onTap: () => onTap(2)),
            _NavItem(icon: Icons.mail_outline_rounded,   label: 'Messages', index: 3, current: currentIndex, onTap: onTap),
            _NavItem(icon: Icons.person_outline_rounded, label: 'Profile',  index: 4, current: currentIndex, onTap: onTap),
          ]),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index, current;
  final ValueChanged<int> onTap;
  const _NavItem({required this.icon, required this.label,
    required this.index, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = index == current;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 64,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: active
                  ? BoxDecoration(color: kDarkRed.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12))
                  : null,
              child: Icon(icon, color: active ? kDarkRed : kTextMuted, size: 22)),
            const SizedBox(height: 3),
            Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
              color: active ? kDarkRed : kTextMuted)),
          ]),
        ),
      ),
    );
  }
}

class _NavPostButton extends StatelessWidget {
  final VoidCallback onTap;
  const _NavPostButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          height: 64,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: kDarkRed, shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: kDarkRed.withOpacity(0.4),
                  blurRadius: 12, offset: const Offset(0, 4))]),
              child: const Icon(Icons.home_work_rounded, color: Colors.white, size: 22)),
            const SizedBox(height: 3),
            const Text('My Posts', style: TextStyle(
              fontSize: 10, fontWeight: FontWeight.w600, color: kTextMuted)),
          ]),
        ),
      ),
    );
  }
}
