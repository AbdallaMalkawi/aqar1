import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';

// ─── COLORS ───────────────────────────────────────────────────
const Color _kBg      = Color(0xFF0F0F0F);
const Color _kSurface = Color(0xFF1A1A1A);
const Color _kDarkRed = Color(0xFF8B1A1A);
const Color _kAmber   = Color(0xFFD4843A);
const Color _kGreen   = Color(0xFF4CAF7D);
const Color _kText    = Color(0xFFF0EDE8);
const Color _kTextSub = Color(0xFF9A9390);
const Color _kMuted   = Color(0xFF6B6560);
const Color _kFieldBd = Color(0x14FFFFFF);
const Color _kFieldBg = Color(0x0AFFFFFF);

// ─── DUMMY LISTINGS ───────────────────────────────────────────
final List<Map<String, dynamic>> _dummyListings = [
  {
    'id': '1',
    'title': 'Al-Husun Contemporary Loft',
    'location': 'Al-Husun, Irbid',
    'price': '450 JOD',
    'priceUnit': '/mo',
    'beds': 3,
    'baths': 2,
    'area': 120,
    'status': 'APPROVED',
    'imageUrl': 'https://images.unsplash.com/photo-1631679706909-1844bbd07221?w=600&q=80',
  },
  {
    'id': '2',
    'title': 'University District Studio',
    'location': 'Irbid City',
    'price': '180 JOD',
    'priceUnit': '/mo',
    'beds': 1,
    'baths': 1,
    'area': 55,
    'status': 'PENDING',
    'imageUrl': 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=600&q=80',
  },
];

// ─── MY LISTINGS SCREEN ───────────────────────────────────────
class MyListingsScreen extends StatefulWidget {
  const MyListingsScreen({super.key});

  @override
  State<MyListingsScreen> createState() => _MyListingsScreenState();
}

class _MyListingsScreenState extends State<MyListingsScreen> {
  List<Map<String, dynamic>> _listings = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchListings();
  }

  Future<void> _fetchListings() async {
    setState(() => _loading = true);
    try {
      final res = await apiService.dio.get('/properties/my');
      setState(() {
        _listings = List<Map<String, dynamic>>.from(res.data);
        _loading = false;
      });
    } catch (_) {
      // Fallback to dummy data
      setState(() { _listings = List.from(_dummyListings); _loading = false; });
    }
  }

  Future<void> _delete(String id) async {
    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _kSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Listing', style: TextStyle(color: _kText, fontWeight: FontWeight.w700)),
        content: const Text('Are you sure you want to delete this listing? This cannot be undone.',
          style: TextStyle(color: _kTextSub, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: _kMuted))),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Color(0xFFB00020)))),
        ],
      ),
    );

    if (confirm != true) return;

    try { await apiService.dio.delete('/properties/$id'); } catch (_) {}
    setState(() => _listings.removeWhere((l) => l['id'] == id));

    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: const Text('Listing deleted'),
        backgroundColor: const Color(0xFFB00020),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: Column(children: [

          // ── Header ─────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            decoration: BoxDecoration(
              color: _kSurface,
              border: Border(bottom: BorderSide(color: _kFieldBd))),
            child: Row(children: [
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('My Listings', style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: _kText)),
                Text('Manage your posted properties',
                  style: TextStyle(fontSize: 12, color: _kTextSub)),
              ])),
              // ── + button to add new listing ─────────────────
              GestureDetector(
                onTap: () => context.push('/post'),
                child: Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: _kDarkRed, shape: BoxShape.circle,
                    boxShadow: [BoxShadow(
                      color: _kDarkRed.withOpacity(0.4),
                      blurRadius: 12, offset: const Offset(0, 4))]),
                  child: const Icon(Icons.add_rounded, color: Colors.white, size: 24))),
            ]),
          ),

          // ── Content ────────────────────────────────────────
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: _kDarkRed))
                : _listings.isEmpty
                    ? _EmptyState(onAdd: () => context.push('/post'))
                    : RefreshIndicator(
                        color: _kDarkRed, backgroundColor: _kSurface,
                        onRefresh: _fetchListings,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _listings.length,
                          itemBuilder: (context, i) {
                            final l = _listings[i];
                            return _ListingCard(
                              listing: l,
                              onEdit: () => context.push('/post'),
                              onDelete: () => _delete(l['id'].toString()));
                          }),
                      ),
          ),
        ]),
      ),
    );
  }
}

// ─── LISTING CARD ─────────────────────────────────────────────
class _ListingCard extends StatelessWidget {
  final Map<String, dynamic> listing;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ListingCard({
    required this.listing,
    required this.onEdit,
    required this.onDelete,
  });

  Color _statusColor(String status) {
    switch (status) {
      case 'APPROVED': return _kGreen;
      case 'REJECTED': return const Color(0xFFB00020);
      default: return _kAmber;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'APPROVED': return Icons.check_circle_rounded;
      case 'REJECTED': return Icons.cancel_rounded;
      default: return Icons.schedule_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final status = listing['status'] as String? ?? 'PENDING';
    final imageUrl = listing['imageUrl'] as String? ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: _kSurface, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kFieldBd)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // ── Image ──────────────────────────────────────────
        Stack(children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: imageUrl.isNotEmpty
                ? Image.network(imageUrl, height: 160, width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(height: 160,
                      color: const Color(0xFF242424),
                      child: const Icon(Icons.home_outlined, color: _kMuted, size: 40)))
                : Container(height: 160, color: const Color(0xFF242424),
                    child: const Icon(Icons.home_outlined, color: _kMuted, size: 40))),

          // Status badge
          Positioned(top: 12, left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _statusColor(status).withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _statusColor(status).withOpacity(0.4))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(_statusIcon(status), color: _statusColor(status), size: 12),
                const SizedBox(width: 5),
                Text(status, style: TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w800,
                  color: _statusColor(status), letterSpacing: 0.5)),
              ]))),
        ]),

        // ── Info ───────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(listing['title'] ?? 'Untitled',
              maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _kText)),
            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.location_on_rounded, color: _kDarkRed, size: 13),
              const SizedBox(width: 4),
              Expanded(child: Text(listing['location'] ?? '',
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: _kTextSub))),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              Text(listing['price'] ?? '',
                style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w900, color: _kDarkRed)),
              Text(listing['priceUnit'] ?? '',
                style: const TextStyle(fontSize: 12, color: _kTextSub)),
              const Spacer(),
              _InfoChip(Icons.bed_outlined, '${listing['beds'] ?? 0} beds'),
              const SizedBox(width: 8),
              _InfoChip(Icons.bathtub_outlined, '${listing['baths'] ?? 0} baths'),
            ]),
            const SizedBox(height: 14),

            // ── Edit / Delete buttons ─────────────────────
            Row(children: [
              Expanded(
                child: GestureDetector(
                  onTap: onEdit,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: _kDarkRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _kDarkRed.withOpacity(0.3))),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.edit_rounded, color: _kDarkRed, size: 15),
                      SizedBox(width: 6),
                      Text('Edit', style: TextStyle(
                        color: _kDarkRed, fontSize: 13, fontWeight: FontWeight.w700)),
                    ])))),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: onDelete,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: const Color(0xFFB00020).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFB00020).withOpacity(0.3))),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.delete_outline_rounded,
                        color: Color(0xFFB00020), size: 15),
                      SizedBox(width: 6),
                      Text('Delete', style: TextStyle(
                        color: Color(0xFFB00020), fontSize: 13,
                        fontWeight: FontWeight.w700)),
                    ])))),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip(this.icon, this.label);

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: _kMuted, size: 13),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 12, color: _kTextSub)),
    ]);
  }
}

// ─── EMPTY STATE ──────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 90, height: 90,
            decoration: BoxDecoration(
              color: _kDarkRed.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.home_work_rounded, color: _kDarkRed, size: 44)),
          const SizedBox(height: 24),
          const Text("You don't have any listings yet",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: _kText)),
          const SizedBox(height: 10),
          const Text(
            'Start posting your properties and reach thousands of potential buyers and renters.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: _kTextSub, height: 1.5)),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              decoration: BoxDecoration(
                color: _kDarkRed, borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(
                  color: _kDarkRed.withOpacity(0.4),
                  blurRadius: 16, offset: const Offset(0, 6))]),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.add_rounded, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('Post Your First Property', style: TextStyle(
                  color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
              ]))),
        ]),
      ),
    );
  }
}
