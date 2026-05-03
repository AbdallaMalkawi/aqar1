import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/property_card.dart';

// ─── COLORS ───────────────────────────────────────────────────
const Color kBg        = Color(0xFF0F0F0F);
const Color kSurface   = Color(0xFF1A1A1A);
const Color kAmber     = Color(0xFFD4843A);
const Color kAmberDark = Color(0xFFC06A20);
const Color kDarkRed   = Color(0xFF8B1A1A);
const Color kText      = Color(0xFFF0EDE8);
const Color kTextSub   = Color(0xFF9A9390);
const Color kTextMuted = Color(0xFF6B6560);
const Color kFieldBg   = Color(0x0AFFFFFF);
const Color kFieldBord = Color(0x14FFFFFF);
const Color kGreen     = Color(0xFF4CAF7D);
const Color kShimmer1  = Color(0xFF1E1E1E);
const Color kShimmer2  = Color(0xFF2A2A2A);

// ─── DUMMY DATA ───────────────────────────────────────────────
final List<PropertyModel> _irbidProperties = [
  PropertyModel(id: '1', title: 'Al-Husun Contemporary Loft', location: 'Al-Husun, Irbid',
    beds: '3', baths: '2', price: '450 JOD', priceUnit: '/mo',
    badge: 'Verified', badgeColor: kGreen,
    imageUrl: 'https://images.unsplash.com/photo-1631679706909-1844bbd07221?w=600&q=80', isFavorite: true),
  PropertyModel(id: '2', title: 'University District Studio', location: 'Irbid City',
    beds: '1', baths: '1', price: '180 JOD', priceUnit: '/mo',
    badge: 'Verified', badgeColor: kGreen,
    imageUrl: 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=600&q=80'),
  PropertyModel(id: '3', title: 'Ramtha Modern Apartment', location: 'Ramtha, Irbid',
    beds: '2', baths: '1', price: '220 JOD', priceUnit: '/mo',
    badge: 'New', badgeColor: kAmber,
    imageUrl: 'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=600&q=80'),
];

final List<PropertyModel> _ammanProperties = [
  PropertyModel(id: '4', title: 'Abdoun Heights Penthouse', location: 'Abdoun, Amman',
    beds: '4', baths: '3', price: '1,200 JOD', priceUnit: '',
    badge: 'Expert Agent', badgeColor: kGreen,
    imageUrl: 'https://images.unsplash.com/photo-1613490493576-7fde63acd811?w=600&q=80', isFavorite: true),
  PropertyModel(id: '5', title: 'Jabal Amman Retreat', location: 'Jabal Amman',
    beds: '2', baths: '2', price: '650 JOD', priceUnit: '/mo',
    badge: 'Verified', badgeColor: kGreen,
    imageUrl: 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=600&q=80'),
  PropertyModel(id: '6', title: 'Sweifieh Luxury Suite', location: 'Sweifieh, Amman',
    beds: '3', baths: '2', price: '900 JOD', priceUnit: '/mo',
    badge: 'Premium', badgeColor: kAmber,
    imageUrl: 'https://images.unsplash.com/photo-1484154218962-a197022b5858?w=600&q=80'),
];

final List<PropertyModel> _recommendedProperties = [
  PropertyModel(id: '7', title: 'Aqaba Sea View Studio', location: 'Aqaba',
    beds: '1', baths: '1', price: '320 JOD', priceUnit: '/mo',
    badge: 'New', badgeColor: kAmber,
    imageUrl: 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=600&q=80'),
  PropertyModel(id: '8', title: 'Zarqa Family Apartment', location: 'Zarqa',
    beds: '3', baths: '2', price: '280 JOD', priceUnit: '/mo',
    badge: 'Verified', badgeColor: kGreen,
    imageUrl: 'https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=600&q=80'),
  PropertyModel(id: '9', title: 'Madaba Stone Villa', location: 'Madaba',
    beds: '4', baths: '3', price: '550 JOD', priceUnit: '/mo',
    badge: 'Verified', badgeColor: kGreen,
    imageUrl: 'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?w=600&q=80'),
  PropertyModel(id: '10', title: 'Salt Old Town Loft', location: 'Salt',
    beds: '2', baths: '1', price: '210 JOD', priceUnit: '/mo',
    badge: 'New', badgeColor: kAmber,
    imageUrl: 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=600&q=80'),
  PropertyModel(id: '11', title: 'Jerash Countryside Home', location: 'Jerash',
    beds: '3', baths: '2', price: '350 JOD', priceUnit: '/mo',
    badge: 'Verified', badgeColor: kGreen,
    imageUrl: 'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?w=600&q=80'),
];

// ─── HOME SCREEN ──────────────────────────────────────────────
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(top: -100, right: -100,
          child: Container(width: 300, height: 300,
            decoration: BoxDecoration(shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [kAmber.withOpacity(0.08), Colors.transparent])))),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: _SearchBar()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(top: 28, bottom: 32),
                children: [

                  // ── Section 1: Irbid ─────────────────────
                  _SectionHeader(
                    title: 'Apartments for rent\nin Irbid',
                    subtitle: 'Discover curated stays in the north',
                    onSeeAll: () => context.push('/map', extra: 'Irbid')),
                  const SizedBox(height: 16),
                  _HorizontalPropertyList(properties: _irbidProperties),
                  const SizedBox(height: 32),

                  // ── Section 2: Amman ─────────────────────
                  _SectionHeader(
                    title: 'Apartments for rent\nin Amman',
                    subtitle: 'Exclusive living in the capital city',
                    onSeeAll: () => context.push('/map', extra: 'Amman')),
                  const SizedBox(height: 16),
                  _HorizontalPropertyList(properties: _ammanProperties),
                  const SizedBox(height: 32),

                  // ── Section 3: AI Recommendations ────────
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          const Text('Recommended for You', style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w700,
                            color: kText, height: 1.2)),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF7C3AED), Color(0xFFD4843A)],
                                begin: Alignment.topLeft, end: Alignment.bottomRight),
                              borderRadius: BorderRadius.circular(20)),
                            child: const Row(mainAxisSize: MainAxisSize.min, children: [
                              Text('✦', style: TextStyle(fontSize: 9, color: Colors.white)),
                              SizedBox(width: 3),
                              Text('AI', style: TextStyle(
                                fontSize: 9, fontWeight: FontWeight.w800,
                                color: Colors.white, letterSpacing: 0.5)),
                            ])),
                        ]),
                        const SizedBox(height: 4),
                        const Text('Latest approved listings just for you',
                          style: TextStyle(fontSize: 13, color: kTextSub)),
                      ])),
                      GestureDetector(
                        onTap: () => context.push('/map'),
                        child: const Row(children: [
                          Text('SEE ALL', style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w700,
                            letterSpacing: 0.8, color: kAmber)),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward, size: 13, color: kAmber),
                        ])),
                    ])),
                  const SizedBox(height: 16),
                  _HorizontalPropertyList(properties: _recommendedProperties),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ]),
        ),
      ],
    );
  }
}

// ─── SEARCH BAR ───────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/map'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: kSurface, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kFieldBord),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3),
            blurRadius: 16, offset: const Offset(0, 4))]),
        child: Row(children: [
          const Icon(Icons.search, color: kAmber, size: 20),
          const SizedBox(width: 12),
          const Expanded(child: Text('Where to next?',
            style: TextStyle(color: kTextMuted, fontSize: 15))),
          const Icon(Icons.mic_none_rounded, color: kDarkRed, size: 20),
        ]),
      ),
    );
  }
}

// ─── SECTION HEADER ───────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onSeeAll;
  const _SectionHeader({required this.title, required this.subtitle, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(
            fontSize: 22, fontWeight: FontWeight.w700, color: kText, height: 1.2)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 13, color: kTextSub)),
        ])),
        GestureDetector(
          onTap: onSeeAll,
          child: const Row(children: [
            Text('SEE ALL', style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: kAmber)),
            SizedBox(width: 4),
            Icon(Icons.arrow_forward, size: 13, color: kAmber),
          ])),
      ]),
    );
  }
}

// ─── HORIZONTAL LIST ──────────────────────────────────────────
class _HorizontalPropertyList extends StatelessWidget {
  final List<PropertyModel> properties;
  const _HorizontalPropertyList({required this.properties});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: properties.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, i) => PropertyCard(property: properties[i]),
      ),
    );
  }
}
