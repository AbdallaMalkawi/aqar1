import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';

// ─── COLORS ───────────────────────────────────────────────────
const Color _kSurface  = Color(0xFF1A1A1A);
const Color _kSurface2 = Color(0xFF242424);
const Color _kAmber    = Color(0xFFD4843A);
const Color _kText     = Color(0xFFF0EDE8);
const Color _kTextSub  = Color(0xFF9A9390);
const Color _kMuted    = Color(0xFF6B6560);
const Color _kFieldBrd = Color(0x14FFFFFF);

// ─── PROPERTY MODEL ───────────────────────────────────────────
class PropertyModel {
  final String id;
  final String title;
  final String location;
  final String beds;
  final String baths;
  final String price;
  final String priceUnit;
  final String badge;
  final Color badgeColor;
  final String imageUrl;
  bool isFavorite;

  PropertyModel({
    required this.id,
    required this.title,
    required this.location,
    required this.beds,
    required this.baths,
    required this.price,
    required this.priceUnit,
    required this.badge,
    required this.badgeColor,
    required this.imageUrl,
    this.isFavorite = false,
  });
}

// ─── PROPERTY CARD WIDGET ─────────────────────────────────────
class PropertyCard extends StatefulWidget {
  final PropertyModel property;
  final double width;
  final ValueChanged<bool>? onFavoriteChanged;

  const PropertyCard({
    super.key,
    required this.property,
    this.width = 230,
    this.onFavoriteChanged,
  });

  @override
  State<PropertyCard> createState() => _PropertyCardState();
}

class _PropertyCardState extends State<PropertyCard> {
  bool _loadingFav = false;

  Future<void> _toggleFavorite() async {
    if (_loadingFav) return;
    final p = widget.property;
    final wasLiked = p.isFavorite;

    setState(() { p.isFavorite = !wasLiked; _loadingFav = true; });

    try {
      if (!wasLiked) {
        await apiService.dio.post('/favorites/${p.id}');
      } else {
        await apiService.dio.delete('/favorites/${p.id}');
      }
      widget.onFavoriteChanged?.call(p.isFavorite);
    } on DioException catch (_) {
      if (mounted) setState(() => p.isFavorite = wasLiked);
    } finally {
      if (mounted) setState(() => _loadingFav = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.property;

    return GestureDetector(
      onTap: () => context.push('/property/${p.id}'),
      child: Container(
        width: widget.width,
        // ── FIX: constrain height so card never overflows ────
        constraints: const BoxConstraints(minHeight: 260),
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _kFieldBrd),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 16, offset: const Offset(0, 6)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // ← FIX: don't expand beyond content
          children: [

            // ── Photo ─────────────────────────────────────────
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Image.network(
                    p.imageUrl,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, progress) {
                      if (progress == null) return child;
                      // ── FIX: show placeholder while image loads ──
                      return Container(
                        height: 160, color: _kSurface2,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: _kAmber, strokeWidth: 2)));
                    },
                    errorBuilder: (_, __, ___) => Container(
                      height: 160, color: _kSurface2,
                      child: const Center(
                        child: Icon(Icons.home_outlined, color: _kMuted, size: 40))),
                  ),
                ),
                // Gradient overlay
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black.withOpacity(0.3)])),
                    ),
                  ),
                ),

                // ── Heart icon — FIX: 48x48 tap target ────────
                Positioned(
                  top: 8, right: 8,
                  child: GestureDetector(
                    onTap: _toggleFavorite,
                    // ── FIX: wrap in SizedBox for 48x48 tap target
                    child: SizedBox(
                      width: 48, height: 48,
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: p.isFavorite
                                ? _kAmber.withOpacity(0.15)
                                : _kSurface.withOpacity(0.85),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: p.isFavorite
                                  ? _kAmber.withOpacity(0.4)
                                  : Colors.transparent),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 8)],
                          ),
                          child: _loadingFav
                              ? const Padding(
                                  padding: EdgeInsets.all(9),
                                  child: CircularProgressIndicator(
                                    color: _kAmber, strokeWidth: 1.5))
                              : Icon(
                                  p.isFavorite
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  color: p.isFavorite ? _kAmber : _kMuted,
                                  size: 18),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // ── Info ──────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── FIX: title never truncates weirdly on small screens
                  Text(
                    p.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700,
                      color: _kText, height: 1.3)),
                  const SizedBox(height: 4),

                  // ── FIX: location line with icon, constrained
                  Row(children: [
                    const Icon(Icons.location_on_outlined,
                      color: _kMuted, size: 12),
                    const SizedBox(width: 3),
                    Expanded(child: Text(
                      p.location,
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: _kMuted))),
                  ]),
                  const SizedBox(height: 8),

                  // ── Beds / baths ──────────────────────────────
                  Row(children: [
                    const Icon(Icons.bed_outlined, color: _kMuted, size: 13),
                    const SizedBox(width: 4),
                    Text('${p.beds} Bed${p.beds == "1" ? "" : "s"}',
                      style: const TextStyle(fontSize: 12, color: _kTextSub)),
                    const SizedBox(width: 10),
                    const Icon(Icons.bathtub_outlined, color: _kMuted, size: 13),
                    const SizedBox(width: 4),
                    Text('${p.baths} Bath${p.baths == "1" ? "" : "s"}',
                      style: const TextStyle(fontSize: 12, color: _kTextSub)),
                  ]),
                  const SizedBox(height: 10),

                  // ── Badge + price — FIX: use Flexible to prevent overflow
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Badge
                      Flexible(
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.verified_rounded,
                            color: p.badgeColor, size: 13),
                          const SizedBox(width: 4),
                          Flexible(child: Text(
                            p.badge,
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11, color: p.badgeColor,
                              fontWeight: FontWeight.w600))),
                        ]),
                      ),
                      const SizedBox(width: 8),
                      // Price — FIX: no overflow when price is long
                      Flexible(
                        child: RichText(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(children: [
                            TextSpan(text: p.price, style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w800,
                              color: _kAmber)),
                            TextSpan(text: p.priceUnit, style: const TextStyle(
                              fontSize: 11, color: _kTextSub)),
                          ])),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
