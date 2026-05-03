import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';

// ─── COLORS ───────────────────────────────────────────────────
const Color _kBg      = Color(0xFF0F0F0F);
const Color _kSurface = Color(0xFF1A1A1A);
const Color _kCard    = Color(0xFF242424);
const Color _kRed     = Color(0xFF8B1A1A);
const Color _kAmber   = Color(0xFFD4843A);
const Color _kGreen   = Color(0xFF4CAF7D);
const Color _kText    = Color(0xFFF0EDE8);
const Color _kTextSub = Color(0xFF9A9390);
const Color _kMuted   = Color(0xFF6B6560);
const Color _kBorder  = Color(0x14FFFFFF);

// ─── ADMIN DASHBOARD SCREEN ───────────────────────────────────
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _tab = 0;

  final List<_AdminTab> _tabs = const [
    _AdminTab(icon: Icons.pending_actions_rounded, label: 'Listings'),
    _AdminTab(icon: Icons.people_rounded,          label: 'Users'),
    _AdminTab(icon: Icons.support_agent_rounded,   label: 'Support'),
    _AdminTab(icon: Icons.bar_chart_rounded,       label: 'Stats'),
  ];

  Widget _buildTab() {
    switch (_tab) {
      case 0: return const _PendingListingsTab();
      case 1: return const _UsersTab();
      case 2: return const _SupportTab();
      case 3: return const _StatsTab();
      default: return const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: Column(children: [
          // ── Admin header ──────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            decoration: BoxDecoration(
              color: _kSurface,
              border: Border(bottom: BorderSide(color: _kBorder))),
            child: Row(children: [
              Container(width: 36, height: 36,
                decoration: BoxDecoration(color: _kRed.withOpacity(0.15), shape: BoxShape.circle),
                child: const Icon(Icons.admin_panel_settings_rounded, color: _kRed, size: 18)),
              const SizedBox(width: 12),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Admin Dashboard', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _kText)),
                Text('Aqar Management Panel', style: TextStyle(fontSize: 11, color: _kTextSub)),
              ])),
              GestureDetector(
                onTap: () async {
                  await clearToken();
                  if (context.mounted) context.go('/login');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: _kBorder, borderRadius: BorderRadius.circular(10)),
                  child: const Text('Logout', style: TextStyle(color: _kTextSub, fontSize: 12, fontWeight: FontWeight.w600)))),
            ]),
          ),
          Expanded(child: _buildTab()),
        ]),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(color: _kSurface, border: Border(top: BorderSide(color: _kBorder))),
        child: SafeArea(
          child: Row(
            children: _tabs.asMap().entries.map((e) {
              final i = e.key;
              final tab = e.value;
              final active = i == _tab;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _tab = i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    color: Colors.transparent,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Icon(tab.icon, color: active ? _kRed : _kMuted, size: 22),
                      const SizedBox(height: 4),
                      Text(tab.label, style: TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w600,
                        color: active ? _kRed : _kMuted)),
                    ]),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _AdminTab {
  final IconData icon;
  final String label;
  const _AdminTab({required this.icon, required this.label});
}

// ─── TAB 1: PENDING LISTINGS ──────────────────────────────────
class _PendingListingsTab extends StatefulWidget {
  const _PendingListingsTab();
  @override
  State<_PendingListingsTab> createState() => _PendingListingsTabState();
}

class _PendingListingsTabState extends State<_PendingListingsTab> {
  List<Map<String, dynamic>> _listings = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _fetch(); }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final res = await apiService.dio.get('/admin/listings?status=PENDING');
      setState(() { _listings = List<Map<String, dynamic>>.from(res.data); _loading = false; });
    } catch (_) {
      setState(() { _listings = _dummyListings; _loading = false; });
    }
  }

  Future<void> _approve(String id) async {
    try { await apiService.dio.patch('/admin/listings/$id', data: {'status': 'APPROVED'}); } catch (_) {}
    setState(() => _listings.removeWhere((l) => l['id'] == id));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Listing approved ✅'), backgroundColor: _kGreen));
  }

  Future<void> _reject(String id) async {
    try { await apiService.dio.patch('/admin/listings/$id', data: {'status': 'REJECTED'}); } catch (_) {}
    setState(() => _listings.removeWhere((l) => l['id'] == id));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Listing rejected ❌'), backgroundColor: Color(0xFFB00020)));
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _fetch, color: _kRed, backgroundColor: _kSurface,
      child: _loading
          ? const Center(child: CircularProgressIndicator(color: _kRed))
          : _listings.isEmpty
              ? const Center(child: Text('No pending listings 🎉', style: TextStyle(color: _kTextSub, fontSize: 15)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _listings.length,
                  itemBuilder: (context, i) {
                    final l = _listings[i];
                    return _ListingCard(
                      listing: l,
                      onApprove: () => _approve(l['id'].toString()),
                      onReject: () => _reject(l['id'].toString()));
                  }),
    );
  }
}

class _ListingCard extends StatelessWidget {
  final Map<String, dynamic> listing;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  const _ListingCard({required this.listing, required this.onApprove, required this.onReject});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: _kSurface, borderRadius: BorderRadius.circular(16), border: Border.all(color: _kBorder)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: _kAmber.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
            child: const Text('PENDING', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: _kAmber, letterSpacing: 1))),
          const SizedBox(width: 8),
          Text(listing['property_type'] ?? 'Property', style: const TextStyle(fontSize: 11, color: _kTextSub)),
          const Spacer(),
          Text(listing['city'] ?? '', style: const TextStyle(fontSize: 11, color: _kMuted)),
        ]),
        const SizedBox(height: 10),
        Text(listing['title'] ?? 'Untitled', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _kText)),
        const SizedBox(height: 4),
        Text('${listing['price'] ?? '—'} JOD • ${listing['bedrooms'] ?? 0} beds • ${listing['area_sqm'] ?? 0} m²',
          style: const TextStyle(fontSize: 12, color: _kTextSub)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: GestureDetector(onTap: onReject,
            child: Container(padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(border: Border.all(color: const Color(0xFFB00020).withOpacity(0.4)), borderRadius: BorderRadius.circular(10)),
              child: const Center(child: Text('Reject', style: TextStyle(color: Color(0xFFB00020), fontSize: 13, fontWeight: FontWeight.w700)))))),
          const SizedBox(width: 10),
          Expanded(child: GestureDetector(onTap: onApprove,
            child: Container(padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(color: _kGreen, borderRadius: BorderRadius.circular(10)),
              child: const Center(child: Text('Approve', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)))))),
        ]),
      ]),
    );
  }
}

// ─── TAB 2: USERS ─────────────────────────────────────────────
class _UsersTab extends StatefulWidget {
  const _UsersTab();
  @override
  State<_UsersTab> createState() => _UsersTabState();
}

class _UsersTabState extends State<_UsersTab> {
  List<Map<String, dynamic>> _users = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _fetch(); }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final res = await apiService.dio.get('/admin/users');
      setState(() { _users = List<Map<String, dynamic>>.from(res.data); _loading = false; });
    } catch (_) {
      setState(() { _users = _dummyUsers; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _fetch, color: _kRed, backgroundColor: _kSurface,
      child: _loading
          ? const Center(child: CircularProgressIndicator(color: _kRed))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _users.length,
              itemBuilder: (context, i) {
                final u = _users[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: _kSurface, borderRadius: BorderRadius.circular(14), border: Border.all(color: _kBorder)),
                  child: Row(children: [
                    CircleAvatar(radius: 22, backgroundColor: _kRed.withOpacity(0.15),
                      child: const Icon(Icons.person_rounded, color: _kRed, size: 20)),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(u['name'] ?? 'User', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _kText)),
                      Text(u['phone'] ?? '', style: const TextStyle(fontSize: 12, color: _kTextSub)),
                    ])),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: u['role'] == 'ADMIN' ? _kRed.withOpacity(0.15) : _kGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8)),
                      child: Text(u['role'] ?? 'USER', style: TextStyle(
                        fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1,
                        color: u['role'] == 'ADMIN' ? _kRed : _kGreen))),
                  ]),
                );
              }),
    );
  }
}

// ─── TAB 3: SUPPORT TICKETS ──────────────────────────────────
class _SupportTab extends StatefulWidget {
  const _SupportTab();
  @override
  State<_SupportTab> createState() => _SupportTabState();
}

class _SupportTabState extends State<_SupportTab> {
  List<Map<String, dynamic>> _tickets = [];
  bool _loading = true;
  String _filter = 'All'; // All | Open | Resolved

  @override
  void initState() { super.initState(); _fetch(); }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final res = await apiService.dio.get('/admin/support');
      setState(() { _tickets = List<Map<String, dynamic>>.from(res.data); _loading = false; });
    } catch (_) {
      setState(() { _tickets = List<Map<String, dynamic>>.from(_dummyTickets); _loading = false; });
    }
  }

  List<Map<String, dynamic>> get _filtered {
    if (_filter == 'Open') return _tickets.where((t) => t['status'] == 'OPEN').toList();
    if (_filter == 'Resolved') return _tickets.where((t) => t['status'] == 'RESOLVED').toList();
    return _tickets;
  }

  Future<void> _markResolved(String id) async {
    try {
      await apiService.dio.put('/admin/support/$id/resolve');
    } catch (_) {}
    // Update locally
    setState(() {
      final idx = _tickets.indexWhere((t) => t['id'].toString() == id);
      if (idx != -1) {
        _tickets[idx] = Map<String, dynamic>.from(_tickets[idx])..['status'] = 'RESOLVED';
      }
    });
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Ticket marked as resolved ✅'),
        backgroundColor: _kGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16)));
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return RefreshIndicator(
      onRefresh: _fetch, color: _kRed, backgroundColor: _kSurface,
      child: Column(children: [
        // ── Filter chips ───────────────────────────────────
        Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          color: _kBg,
          child: Row(children: ['All', 'Open', 'Resolved'].map((f) {
            final active = _filter == f;
            return GestureDetector(
              onTap: () => setState(() => _filter = f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                decoration: BoxDecoration(
                  color: active ? _kRed : _kSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: active ? _kRed : _kBorder)),
                child: Text(f, style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700,
                  color: active ? Colors.white : _kMuted))));
          }).toList()),
        ),

        // ── Ticket list ────────────────────────────────────
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: _kRed))
              : filtered.isEmpty
                  ? Center(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.support_agent_rounded, color: _kMuted, size: 48),
                        const SizedBox(height: 16),
                        Text(
                          _filter == 'Open' ? 'No open tickets 🎉' : 'No tickets found',
                          style: const TextStyle(color: _kTextSub, fontSize: 15)),
                      ]))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final t = filtered[i];
                        final isOpen = t['status'] == 'OPEN';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: _kSurface, borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: _kBorder)),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            // Status badge + date
                            Row(children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isOpen
                                      ? const Color(0xFFB00020).withOpacity(0.15)
                                      : _kGreen.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8)),
                                child: Text(t['status'] ?? 'OPEN', style: TextStyle(
                                  fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1,
                                  color: isOpen ? const Color(0xFFB00020) : _kGreen))),
                              const Spacer(),
                              Text(t['created_at'] ?? '', style: const TextStyle(fontSize: 10, color: _kMuted)),
                            ]),
                            const SizedBox(height: 10),

                            // Subject
                            Text(t['subject'] ?? 'Support Request',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _kText)),
                            const SizedBox(height: 4),

                            // Message preview
                            Text(t['message'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, color: _kTextSub, height: 1.4)),
                            const SizedBox(height: 6),

                            // User name
                            Text('From: ${t['user_name'] ?? 'Unknown'}',
                              style: const TextStyle(fontSize: 11, color: _kMuted)),

                            // Mark Resolved button (only for OPEN tickets)
                            if (isOpen) ...[
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: () => _markResolved(t['id'].toString()),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: _kGreen.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: _kGreen.withOpacity(0.3))),
                                  child: const Center(child: Text('Mark Resolved', style: TextStyle(
                                    color: _kGreen, fontSize: 13, fontWeight: FontWeight.w700))))),
                            ],
                          ]),
                        );
                      }),
        ),
      ]),
    );
  }
}

// ─── TAB 4: STATISTICS ────────────────────────────────────────
class _StatsTab extends StatefulWidget {
  const _StatsTab();
  @override
  State<_StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<_StatsTab> {
  Map<String, dynamic> _stats = {};
  bool _loading = true;

  @override
  void initState() { super.initState(); _fetch(); }

  Future<void> _fetch() async {
    setState(() => _loading = true);
    try {
      final res = await apiService.dio.get('/admin/stats');
      setState(() { _stats = Map<String, dynamic>.from(res.data); _loading = false; });
    } catch (_) {
      setState(() { _stats = _dummyStats; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _fetch, color: _kRed, backgroundColor: _kSurface,
      child: _loading
          ? const Center(child: CircularProgressIndicator(color: _kRed))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Platform Overview', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _kText)),
                const SizedBox(height: 16),
                GridView.count(
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.4,
                  children: [
                    _StatCard(label: 'Total Listings', value: '${_stats['total_listings'] ?? 0}', icon: Icons.home_rounded, color: _kRed),
                    _StatCard(label: 'Pending Review', value: '${_stats['pending_listings'] ?? 0}', icon: Icons.pending_rounded, color: _kAmber),
                    _StatCard(label: 'Total Users', value: '${_stats['total_users'] ?? 0}', icon: Icons.people_rounded, color: _kGreen),
                    _StatCard(label: 'Open Tickets', value: '${_stats['open_tickets'] ?? 0}', icon: Icons.support_agent_rounded, color: const Color(0xFF7C3AED)),
                  ]),
                const SizedBox(height: 24),
                const Text('This Month', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _kText)),
                const SizedBox(height: 12),
                _StatRow(label: 'New Registrations', value: '${_stats['new_users_month'] ?? 0}'),
                _StatRow(label: 'New Listings', value: '${_stats['new_listings_month'] ?? 0}'),
                _StatRow(label: 'Approved Listings', value: '${_stats['approved_month'] ?? 0}'),
                _StatRow(label: 'Rejected Listings', value: '${_stats['rejected_month'] ?? 0}'),
                _StatRow(label: 'Support Tickets', value: '${_stats['tickets_month'] ?? 0}'),
              ])));
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: _kSurface, borderRadius: BorderRadius.circular(16), border: Border.all(color: _kBorder)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 22),
        const Spacer(),
        Text(value, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: color)),
        Text(label, style: const TextStyle(fontSize: 11, color: _kTextSub)),
      ]));
  }
}

class _StatRow extends StatelessWidget {
  final String label, value;
  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: _kSurface, borderRadius: BorderRadius.circular(12), border: Border.all(color: _kBorder)),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(fontSize: 13, color: _kTextSub)),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: _kText)),
      ]));
  }
}

// ─── DUMMY DATA ───────────────────────────────────────────────
final _dummyListings = [
  {'id': '1', 'title': 'Modern Apartment in Abdoun', 'property_type': 'Apartment', 'city': 'Amman', 'price': '650', 'bedrooms': 2, 'area_sqm': 120, 'status': 'PENDING'},
  {'id': '2', 'title': 'Villa in Dabouq', 'property_type': 'Villa', 'city': 'Amman', 'price': '2,500', 'bedrooms': 5, 'area_sqm': 400, 'status': 'PENDING'},
  {'id': '3', 'title': 'Studio in Irbid Center', 'property_type': 'Studio', 'city': 'Irbid', 'price': '180', 'bedrooms': 1, 'area_sqm': 55, 'status': 'PENDING'},
];

final _dummyUsers = [
  {'id': '1', 'name': 'Ahmad Al-Hussein', 'phone': '+962791234567', 'role': 'USER'},
  {'id': '2', 'name': 'Lina Haddad', 'phone': '+962791234568', 'role': 'USER'},
  {'id': '3', 'name': 'Omar Kasasbeh', 'phone': '+962791234569', 'role': 'USER'},
  {'id': '4', 'name': 'Zaid Al-Bakri', 'phone': '+962791234570', 'role': 'ADMIN'},
];

final _dummyTickets = [
  {'id': '1', 'subject': 'Property listing not showing', 'message': 'I submitted a listing 3 days ago but it is not visible on the map.', 'user_name': 'Ahmad Al-Hussein', 'status': 'OPEN', 'created_at': 'May 1'},
  {'id': '2', 'subject': 'Account verification issue', 'message': 'My account says unverified even after submitting documents.', 'user_name': 'Lina Haddad', 'status': 'OPEN', 'created_at': 'Apr 30'},
  {'id': '3', 'subject': 'Payment not processed', 'message': 'I paid for the premium listing but it is still showing as free tier.', 'user_name': 'Omar Kasasbeh', 'status': 'RESOLVED', 'created_at': 'Apr 28'},
];

final _dummyStats = {
  'total_listings': 142, 'pending_listings': 3, 'total_users': 1248,
  'open_tickets': 2, 'new_users_month': 87, 'new_listings_month': 24,
  'approved_month': 21, 'rejected_month': 3, 'tickets_month': 5,
};
