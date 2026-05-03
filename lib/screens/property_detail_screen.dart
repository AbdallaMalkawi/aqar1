import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';

// ─── COLORS ───────────────────────────────────────────────────
const Color _kBg       = Color(0xFF0F0F0F);
const Color _kSurface  = Color(0xFF1A1A1A);
const Color _kSurface2 = Color(0xFF242424);
const Color _kDarkRed  = Color(0xFF8B1A1A);
const Color _kAmber    = Color(0xFFD4843A);
const Color _kText     = Color(0xFFF0EDE8);
const Color _kTextSub  = Color(0xFF9A9390);
const Color _kMuted    = Color(0xFF6B6560);
const Color _kGreen    = Color(0xFF4CAF7D);
const Color _kFieldBd  = Color(0x14FFFFFF);
const Color _kFieldBg  = Color(0x0AFFFFFF);

// ─── POI DATA ─────────────────────────────────────────────────
const _poiData = {
  'mosque':      {'emoji': '🕌', 'ar': 'مسجد',      'icon': Icons.mosque_rounded},
  'school':      {'emoji': '🏫', 'ar': 'مدرسة',     'icon': Icons.school_rounded},
  'pharmacy':    {'emoji': '💊', 'ar': 'صيدلية',    'icon': Icons.local_pharmacy_rounded},
  'hospital':    {'emoji': '🏥', 'ar': 'مستشفى',   'icon': Icons.local_hospital_rounded},
  'supermarket': {'emoji': '🛒', 'ar': 'سوبرماركت', 'icon': Icons.shopping_cart_rounded},
  'bakery':      {'emoji': '🥖', 'ar': 'مخبز',      'icon': Icons.bakery_dining_rounded},
  'park':        {'emoji': '🌳', 'ar': 'حديقة',     'icon': Icons.park_rounded},
  'gym':         {'emoji': '🏋️', 'ar': 'جيم',       'icon': Icons.fitness_center_rounded},
  'clinic':      {'emoji': '🩺', 'ar': 'عيادة',     'icon': Icons.medical_services_rounded},
  'restaurant':  {'emoji': '🍽️', 'ar': 'مطعم',      'icon': Icons.restaurant_rounded},
};

// ─── DUMMY PROPERTY DATA ──────────────────────────────────────
class _PropertyDetail {
  final String id, ownerId, title, location, price, priceUnit;
  final double lat, lng;
  final String ownerName, ownerSince;
  final bool ownerVerified;
  final String description;
  final List<String> images;
  final int beds, baths, area;
  final List<String> amenities;
  final String? tourUrl;
  final List<String> nearbyPois;

  const _PropertyDetail({
    required this.id, required this.ownerId,
    required this.title, required this.location,
    required this.price, required this.priceUnit,
    required this.lat, required this.lng,
    required this.ownerName, required this.ownerSince,
    required this.ownerVerified, required this.description,
    required this.images, required this.beds, required this.baths,
    required this.area, required this.amenities,
    this.tourUrl, this.nearbyPois = const [],
  });
}

final _dummy = _PropertyDetail(
  id: '1', ownerId: 'owner_42',
  title: 'Al-Husun Contemporary Loft',
  location: 'Al-Husun, Irbid, Jordan',
  price: '450 JOD', priceUnit: '/mo',
  lat: 32.5556, lng: 35.8500,
  ownerName: 'Ahmad Al-Khalidi',
  ownerSince: 'Member since 2021',
  ownerVerified: true,
  description:
    'A stunning contemporary loft in the heart of Al-Husun, featuring high ceilings, '
    'modern finishes, and breathtaking views of the northern highlands. '
    'Perfect for professionals or small families seeking comfort and style.',
  images: [
    'https://images.unsplash.com/photo-1631679706909-1844bbd07221?w=800&q=80',
    'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=400&q=80',
    'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=400&q=80',
    'https://images.unsplash.com/photo-1484154218962-a197022b5858?w=400&q=80',
    'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=400&q=80',
    'https://images.unsplash.com/photo-1613490493576-7fde63acd811?w=400&q=80',
  ],
  beds: 3, baths: 2, area: 145,
  amenities: ['WiFi', 'Parking', 'Air Con', 'Balcony', 'Security', 'Gym', 'Pool', 'Elevator'],
  tourUrl: 'https://kuula.co/share/collection/7Pnzk',
  nearbyPois: ['mosque', 'school', 'supermarket', 'pharmacy', 'park'],
);

// ─── PROPERTY DETAIL SCREEN ───────────────────────────────────
class PropertyDetailScreen extends StatefulWidget {
  final String id;
  const PropertyDetailScreen({super.key, required this.id});

  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  final _property = _dummy;
  bool _isFavorite = false;
  bool _favLoading = false;

  Future<void> _toggleFavorite() async {
    if (_favLoading) return;
    final wasLiked = _isFavorite;
    setState(() { _isFavorite = !wasLiked; _favLoading = true; });
    try {
      if (!wasLiked) {
        await apiService.dio.post('/favorites/${_property.id}');
      } else {
        await apiService.dio.delete('/favorites/${_property.id}');
      }
    } on DioException catch (_) {
      if (mounted) setState(() => _isFavorite = wasLiked);
    } finally {
      if (mounted) setState(() => _favLoading = false);
    }
  }

  Future<void> _shareProperty() async {
    final p = _property;
    await Share.share(
      '🏠 Check out this property on Aqar!\n\n'
      '${p.title}\n📍 ${p.location}\n💰 ${p.price}${p.priceUnit}\n\n'
      'https://aqar.app/property/${p.id}',
      subject: p.title);
  }

  void _sendMessage() => context.push('/chat/${_property.ownerId}',
    extra: {'propertyId': _property.id, 'ownerId': _property.ownerId});

  Future<void> _openInMaps() async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${_property.lat},${_property.lng}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openVirtualTour() async {
    final url = _property.tourUrl;
    if (url == null) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Virtual tour unavailable'),
        backgroundColor: const Color(0xFFB00020),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _property;
    final hasPois = p.nearbyPois.isNotEmpty;

    return Scaffold(
      backgroundColor: _kBg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _ImageGallery(images: p.images)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([

                    // ── Title + Heart ─────────────────────────
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: Text(p.title,
                        // ── FIX: allow title to wrap on small screens
                        maxLines: 3, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800,
                          color: _kText, height: 1.2))),
                      const SizedBox(width: 12),
                      // ── FIX: 48x48 tap target for heart ─────
                      GestureDetector(
                        onTap: _toggleFavorite,
                        child: SizedBox(
                          width: 48, height: 48,
                          child: Center(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: _isFavorite
                                    ? _kAmber.withOpacity(0.15)
                                    : _kSurface,
                                shape: BoxShape.circle,
                                border: Border.all(color: _kFieldBd)),
                              child: _favLoading
                                  ? const Padding(padding: EdgeInsets.all(10),
                                      child: CircularProgressIndicator(
                                        color: _kAmber, strokeWidth: 2))
                                  : Icon(
                                      _isFavorite
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      color: _isFavorite ? _kAmber : _kMuted,
                                      size: 20)),
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 10),

                    // ── Location ──────────────────────────────
                    Row(children: [
                      const Icon(Icons.location_on_rounded, color: _kDarkRed, size: 16),
                      const SizedBox(width: 4),
                      Expanded(child: Text(p.location,
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: _kTextSub, fontSize: 13))),
                    ]),
                    const SizedBox(height: 16),

                    // ── Price ─────────────────────────────────
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      // ── FIX: Flexible prevents price overflow on small screens
                      Flexible(child: Text(p.price,
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 28, fontWeight: FontWeight.w900,
                          color: _kDarkRed))),
                      Padding(padding: const EdgeInsets.only(bottom: 4, left: 4),
                        child: Text(p.priceUnit,
                          style: const TextStyle(fontSize: 14, color: _kTextSub))),
                    ]),
                    const SizedBox(height: 20),

                    // ── Stats ─────────────────────────────────
                    // ── FIX: Wrap instead of Row to prevent overflow on tiny screens
                    Wrap(spacing: 10, runSpacing: 8, children: [
                      _StatChip(icon: Icons.bed_outlined, label: '${p.beds} Beds'),
                      _StatChip(icon: Icons.bathtub_outlined, label: '${p.baths} Baths'),
                      _StatChip(icon: Icons.straighten_rounded, label: '${p.area} m²'),
                    ]),
                    const SizedBox(height: 24),

                    // ── Amenities ─────────────────────────────
                    const Text('AMENITIES', style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700,
                      letterSpacing: 1.5, color: _kMuted)),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8,
                      children: p.amenities
                        .map((a) => _AmenityChip(label: a)).toList()),
                    const SizedBox(height: 16),

                    // ── 3D Virtual Tour ───────────────────────
                    Visibility(
                      visible: p.tourUrl != null,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                        // ── FIX: minimum tap height 48px ───────
                        GestureDetector(
                          onTap: _openVirtualTour,
                          child: Container(
                            width: double.infinity,
                            // ── FIX: ensure at least 48px height
                            constraints: const BoxConstraints(minHeight: 52),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: _kDarkRed,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [BoxShadow(
                                color: _kDarkRed.withOpacity(0.35),
                                blurRadius: 16, offset: const Offset(0, 6))]),
                            child: const Row(mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                              Icon(Icons.view_in_ar_rounded, color: Colors.white, size: 20),
                              SizedBox(width: 10),
                              Text('View in 3D', style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w800,
                                color: Colors.white, letterSpacing: 0.3)),
                            ]))),
                        const SizedBox(height: 8),
                        const Text('Powered by Kuula.co — immersive 360° virtual tour',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 10, color: _kMuted)),
                        const SizedBox(height: 16),
                      ]),
                    ),

                    // ── Nearby Places ─────────────────────────
                    if (hasPois) ...[
                      const Divider(color: _kFieldBd),
                      const SizedBox(height: 20),
                      const Text('NEARBY PLACES', style: TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w700,
                        letterSpacing: 1.5, color: _kMuted)),
                      const SizedBox(height: 4),
                      const Text('Within ~500m', style: TextStyle(
                        fontSize: 11, color: _kMuted)),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10, runSpacing: 10,
                        children: p.nearbyPois.map((key) {
                          final poi = _poiData[key];
                          if (poi == null) return const SizedBox.shrink();
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: _kFieldBg,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _kFieldBd)),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              Text(poi['emoji'] as String,
                                style: const TextStyle(fontSize: 16)),
                              const SizedBox(width: 6),
                              // ── FIX: Directionality for Arabic text ──
                              Directionality(
                                textDirection: TextDirection.rtl,
                                child: Text(poi['ar'] as String,
                                  style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600,
                                    color: _kText))),
                            ]),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                    ],

                    const Divider(color: _kFieldBd),
                    const SizedBox(height: 20),

                    // ── Description — FIX: Arabic descriptions wrap RTL ──
                    const Text('ABOUT THIS PROPERTY', style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700,
                      letterSpacing: 1.5, color: _kMuted)),
                    const SizedBox(height: 10),
                    // ── FIX: Directionality wraps description
                    // auto-detects RTL if Arabic text is present
                    Directionality(
                      textDirection: _isArabic(p.description)
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      child: Text(p.description, style: const TextStyle(
                        color: _kTextSub, fontSize: 14, height: 1.6))),
                    const SizedBox(height: 24),
                    const Divider(color: _kFieldBd),
                    const SizedBox(height: 20),

                    // ── Owner ─────────────────────────────────
                    const Text('OWNER', style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700,
                      letterSpacing: 1.5, color: _kMuted)),
                    const SizedBox(height: 12),
                    _OwnerCard(
                      name: p.ownerName, since: p.ownerSince,
                      verified: p.ownerVerified, onMessage: _sendMessage),
                    const SizedBox(height: 24),
                    const Divider(color: _kFieldBd),
                    const SizedBox(height: 20),

                    // ── Mini Map ──────────────────────────────
                    const Text('LOCATION', style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700,
                      letterSpacing: 1.5, color: _kMuted)),
                    const SizedBox(height: 12),
                    _MiniMap(lat: p.lat, lng: p.lng, title: p.title),
                    const SizedBox(height: 12),

                    // ── Open in Maps — FIX: 48px min height ──
                    GestureDetector(
                      onTap: _openInMaps,
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 48),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _kFieldBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _kFieldBd)),
                        child: const Row(mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                          Icon(Icons.open_in_new_rounded, color: _kDarkRed, size: 16),
                          SizedBox(width: 8),
                          Text('OPEN IN MAPS', style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700,
                            letterSpacing: 1.2, color: _kDarkRed)),
                        ]))),
                    const SizedBox(height: 8),
                  ]),
                ),
              ),
            ],
          ),

          // ── Back button — FIX: 48x48 tap target ─────────────
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 8,
            child: GestureDetector(
              onTap: () => context.pop(),
              child: SizedBox(
                width: 48, height: 48,
                child: Center(
                  child: Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: _kBg.withOpacity(0.85),
                      shape: BoxShape.circle,
                      border: Border.all(color: _kFieldBd)),
                    child: const Icon(Icons.arrow_back,
                      color: _kText, size: 18))))),
          ),

          // ── Share button — FIX: 48x48 tap target ─────────────
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 8,
            child: GestureDetector(
              onTap: _shareProperty,
              child: SizedBox(
                width: 48, height: 48,
                child: Center(
                  child: Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: _kBg.withOpacity(0.85),
                      shape: BoxShape.circle,
                      border: Border.all(color: _kFieldBd)),
                    child: const Icon(Icons.share_rounded,
                      color: _kText, size: 18))))),
          ),
        ],
      ),

      // ── Bottom CTA ─────────────────────────────────────────
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        decoration: BoxDecoration(
          color: _kSurface,
          border: Border(top: BorderSide(color: _kFieldBd))),
        child: Row(children: [
          Expanded(child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Monthly Rent',
                style: TextStyle(color: _kMuted, fontSize: 11)),
              // ── FIX: price won't overflow on small screens
              Text(_property.price,
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _kDarkRed, fontSize: 20,
                  fontWeight: FontWeight.w900)),
            ])),
          // ── FIX: button min height 48px ─────────────────────
          ElevatedButton(
            onPressed: _sendMessage,
            style: ElevatedButton.styleFrom(
              backgroundColor: _kDarkRed,
              minimumSize: const Size(120, 48),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14))),
            child: const Text('Send Message', style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white))),
        ]),
      ),
    );
  }

  /// Detects if a string contains Arabic characters
  bool _isArabic(String text) {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(text);
  }
}

// ─── IMAGE GALLERY ────────────────────────────────────────────
class _ImageGallery extends StatelessWidget {
  final List<String> images;
  const _ImageGallery({required this.images});

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox(height: 280, child: _PlaceholderImage());
    final extra = images.length > 4 ? images.length - 4 : 0;
    return SizedBox(
      height: 280,
      child: Row(children: [
        Expanded(flex: 2, child: _NetImage(url: images[0])),
        const SizedBox(width: 2),
        Expanded(child: Column(children: [
          Expanded(child: _NetImage(url: images.length > 1 ? images[1] : '')),
          const SizedBox(height: 2),
          Expanded(child: _NetImage(url: images.length > 2 ? images[2] : '')),
          const SizedBox(height: 2),
          Expanded(child: Stack(fit: StackFit.expand, children: [
            _NetImage(url: images.length > 3 ? images[3] : ''),
            if (extra > 0)
              Container(color: Colors.black54,
                child: Center(child: Text('+$extra', style: const TextStyle(
                  color: Colors.white, fontSize: 18,
                  fontWeight: FontWeight.w800)))),
          ])),
        ])),
      ]),
    );
  }
}

class _PlaceholderImage extends StatelessWidget {
  const _PlaceholderImage();
  @override
  Widget build(BuildContext context) => Container(
    color: _kSurface2,
    child: const Center(
      child: Icon(Icons.home_outlined, color: _kMuted, size: 60)));
}

class _NetImage extends StatelessWidget {
  final String url;
  const _NetImage({required this.url});

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return Container(color: _kSurface2);
    return Image.network(url,
      fit: BoxFit.cover, width: double.infinity, height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(color: _kSurface2,
          child: const Center(
            child: CircularProgressIndicator(color: _kAmber, strokeWidth: 2)));
      },
      errorBuilder: (_, __, ___) => Container(color: _kSurface2,
        child: const Icon(Icons.home_outlined, color: _kMuted)));
  }
}

// ─── STAT CHIP ────────────────────────────────────────────────
class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      // ── FIX: min height 36px for comfortable tap
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _kFieldBg, borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _kFieldBd)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: _kDarkRed, size: 15),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(
          color: _kText, fontSize: 12, fontWeight: FontWeight.w600)),
      ]));
  }
}

// ─── AMENITY CHIP ─────────────────────────────────────────────
class _AmenityChip extends StatelessWidget {
  final String label;
  const _AmenityChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: _kDarkRed.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kDarkRed.withOpacity(0.3))),
      child: Text(label, style: const TextStyle(
        color: _kDarkRed, fontSize: 12, fontWeight: FontWeight.w600)));
  }
}

// ─── OWNER CARD ───────────────────────────────────────────────
class _OwnerCard extends StatelessWidget {
  final String name, since;
  final bool verified;
  final VoidCallback onMessage;
  const _OwnerCard({required this.name, required this.since,
    required this.verified, required this.onMessage});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kSurface, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kFieldBd)),
      child: Row(children: [
        CircleAvatar(radius: 26,
          backgroundColor: _kDarkRed.withOpacity(0.15),
          child: const Icon(Icons.person_rounded, color: _kDarkRed, size: 28)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // ── FIX: name won't overflow on small screens
          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: _kText, fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(since, style: const TextStyle(color: _kTextSub, fontSize: 12)),
          if (verified) ...[
            const SizedBox(height: 6),
            const Row(children: [
              Icon(Icons.verified_rounded, color: _kGreen, size: 13),
              SizedBox(width: 4),
              Text('VERIFIED OWNER', style: TextStyle(
                color: _kGreen, fontSize: 10,
                fontWeight: FontWeight.w700, letterSpacing: 0.8)),
            ]),
          ],
        ])),
        const SizedBox(width: 10),
        // ── FIX: Message button min 48px height
        GestureDetector(
          onTap: onMessage,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 80),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: _kDarkRed,
              borderRadius: BorderRadius.circular(12)),
            child: const Center(child: Text('Message', style: TextStyle(
              color: Colors.white, fontSize: 12,
              fontWeight: FontWeight.w700))))),
      ]));
  }
}

// ─── MINI MAP ─────────────────────────────────────────────────
class _MiniMap extends StatelessWidget {
  final double lat, lng;
  final String title;
  const _MiniMap({required this.lat, required this.lng, required this.title});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 180,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: LatLng(lat, lng), initialZoom: 14,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none)),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.aqar.app'),
            MarkerLayer(markers: [
              Marker(point: LatLng(lat, lng), width: 40, height: 40,
                child: Container(
                  decoration: const BoxDecoration(
                    color: _kDarkRed, shape: BoxShape.circle),
                  child: const Icon(Icons.home_rounded,
                    color: Colors.white, size: 20))),
            ]),
          ],
        ),
      ),
    );
  }
}
