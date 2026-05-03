import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';
import '../widgets/property_card.dart';

// ─── COLORS ───────────────────────────────────────────────────
const Color _kBg      = Color(0xFF0F0F0F);
const Color _kSurface = Color(0xFF1A1A1A);
const Color _kDarkRed = Color(0xFF8B1A1A);
const Color _kAmber   = Color(0xFFD4843A);
const Color _kText    = Color(0xFFF0EDE8);
const Color _kTextSub = Color(0xFF9A9390);
const Color _kMuted   = Color(0xFF6B6560);
const Color _kFieldBd = Color(0x14FFFFFF);
const Color _kGreen   = Color(0xFF4CAF7D);

// ─── DUMMY DATA ───────────────────────────────────────────────
final List<PropertyModel> _dummyFavorites = [
  PropertyModel(
    id: '1', title: 'Al-Husun Contemporary Loft', location: 'Al-Husun, Irbid',
    beds: '3', baths: '2', price: '450 JOD', priceUnit: '/mo',
    badge: 'Verified', badgeColor: _kGreen,
    imageUrl: 'https://images.unsplash.com/photo-1631679706909-1844bbd07221?w=600&q=80',
    isFavorite: true),
  PropertyModel(
    id: '4', title: 'Abdoun Heights Penthouse', location: 'Abdoun, Amman',
    beds: '4', baths: '3', price: '1,200 JOD', priceUnit: '',
    badge: 'Expert Agent', badgeColor: _kGreen,
    imageUrl: 'https://images.unsplash.com/photo-1613490493576-7fde63acd811?w=600&q=80',
    isFavorite: true),
  PropertyModel(
    id: '5', title: 'Jabal Amman Retreat', location: 'Jabal Amman',
    beds: '2', baths: '2', price: '650 JOD', priceUnit: '/mo',
    badge: 'Verified', badgeColor: _kGreen,
    imageUrl: 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=600&q=80',
    isFavorite: true),
  PropertyModel(
    id: '7', title: 'Aqaba Sea View Studio', location: 'Aqaba',
    beds: '1', baths: '1', price: '320 JOD', priceUnit: '/mo',
    badge: 'New', badgeColor: _kAmber,
    imageUrl: 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=600&q=80',
    isFavorite: true),
];

// ─── WISHLIST SCREEN ──────────────────────────────────────────
class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  late List<PropertyModel> _properties;

  @override
  void initState() {
    super.initState();
    // Always start with dummy data for prototype
    _properties = List.from(_dummyFavorites);
    // Try to fetch real data in background
    _tryFetchFavorites();
  }

  Future<void> _tryFetchFavorites() async {
    try {
      final response = await apiService.dio.get('/favorites');
      final list = (response.data as List).map((j) => PropertyModel(
        id: j['id'].toString(),
        title: j['title'] ?? '',
        location: j['location'] ?? '',
        beds: j['beds']?.toString() ?? '0',
        baths: j['baths']?.toString() ?? '0',
        price: j['price']?.toString() ?? '0 JOD',
        priceUnit: j['priceUnit'] ?? '/mo',
        badge: j['badge'] ?? 'Verified',
        badgeColor: _kGreen,
        imageUrl: j['imageUrl'] ?? '',
        isFavorite: true,
      )).toList();
      if (mounted && list.isNotEmpty) {
        setState(() => _properties = list);
      }
    } catch (_) {
      // Keep dummy data — no error shown
    }
  }

  void _onFavoriteRemoved(String id) {
    setState(() => _properties.removeWhere((p) => p.id == id));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ───────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Wishlist', style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w800, color: _kText)),
                Text('${_properties.length} saved',
                  style: const TextStyle(fontSize: 13, color: _kTextSub)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text('Your saved properties',
              style: TextStyle(fontSize: 13, color: _kMuted))),
          const SizedBox(height: 20),

          // ── Grid ─────────────────────────────────────────
          Expanded(
            child: _properties.isEmpty
                ? _EmptyState()
                : RefreshIndicator(
                    color: _kDarkRed,
                    backgroundColor: _kSurface,
                    onRefresh: () async => _tryFetchFavorites(),
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.72),
                      itemCount: _properties.length,
                      itemBuilder: (context, i) {
                        final p = _properties[i];
                        return _WishlistCard(
                          property: p,
                          onRemoved: () => _onFavoriteRemoved(p.id));
                      }),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── WISHLIST CARD ────────────────────────────────────────────
class _WishlistCard extends StatefulWidget {
  final PropertyModel property;
  final VoidCallback onRemoved;
  const _WishlistCard({required this.property, required this.onRemoved});

  @override
  State<_WishlistCard> createState() => _WishlistCardState();
}

class _WishlistCardState extends State<_WishlistCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _fade = Tween<double>(begin: 1, end: 0).animate(_ctrl);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Future<void> _handleRemove() async {
    try { await apiService.dio.delete('/favorites/${widget.property.id}'); } catch (_) {}
    await _ctrl.forward();
    widget.onRemoved();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: PropertyCard(
        property: widget.property,
        width: double.infinity,
        onFavoriteChanged: (isFav) { if (!isFav) _handleRemove(); },
      ),
    );
  }
}

// ─── EMPTY STATE ──────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 80, height: 80,
            decoration: BoxDecoration(
              color: _kDarkRed.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.favorite_border_rounded,
              color: _kDarkRed, size: 36)),
          const SizedBox(height: 20),
          const Text('No saved properties yet', style: TextStyle(
            fontSize: 18, fontWeight: FontWeight.w700, color: _kText)),
          const SizedBox(height: 8),
          const Text('Tap the heart on any property to save it here for later.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: _kTextSub, height: 1.5)),
          const SizedBox(height: 28),
          GestureDetector(
            onTap: () => context.go('/home'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              decoration: BoxDecoration(color: _kDarkRed, borderRadius: BorderRadius.circular(14)),
              child: const Text('Explore Properties', style: TextStyle(
                color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)))),
        ]),
      ),
    );
  }
}
