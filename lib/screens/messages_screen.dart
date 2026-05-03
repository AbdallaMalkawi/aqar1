import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// ─── COLORS ───────────────────────────────────────────────────
const Color _kBg      = Color(0xFFFAF8F6);
const Color _kSurface = Color(0xFFFFFFFF);
const Color _kDarkRed = Color(0xFF8B1A1A);
const Color _kText    = Color(0xFF1A1C1C);
const Color _kTextSub = Color(0xFF9A9390);
const Color _kMuted   = Color(0xFF6B6560);
const Color _kGreen   = Color(0xFF4CAF7D);
const Color _kBorder  = Color(0xFFEEECEB);
const Color _kPink    = Color(0xFFFFE4E4);

// ─── DUMMY DATA ───────────────────────────────────────────────
class _Conversation {
  final String id;
  final String name;
  final String avatarInitials;
  final String propertyName;
  final String lastMessage;
  final String timestamp;
  final bool isOnline;
  final bool isUnread;
  final bool isArchived;
  final String tab; // 'Buying' or 'Hosting'

  const _Conversation({
    required this.id, required this.name, required this.avatarInitials,
    required this.propertyName, required this.lastMessage, required this.timestamp,
    this.isOnline = false, this.isUnread = false, this.isArchived = false,
    this.tab = 'Buying',
  });
}

final _dummyConversations = [
  _Conversation(id: '1', name: 'Zaid Al-Bakri', avatarInitials: 'ZB',
    propertyName: 'The Penthouse at Abda...', lastMessage: 'Yes, it\'s available for vie...',
    timestamp: 'Yesterday', isOnline: true, isUnread: true, tab: 'Buying'),
  _Conversation(id: '2', name: 'Lina Haddad', avatarInitials: 'LH',
    propertyName: 'Luxury Villa at West A...', lastMessage: 'The price is slightly neg...',
    timestamp: 'Tuesday', isOnline: false, tab: 'Buying'),
  _Conversation(id: '3', name: 'Omar Kasasbeh', avatarInitials: 'OK',
    propertyName: 'Modern Studio in Rain...', lastMessage: 'Thank you for the inform...',
    timestamp: '1wk ago', isOnline: false, isArchived: true, tab: 'Buying'),
  _Conversation(id: '4', name: 'Ahmad Khalil', avatarInitials: 'AK',
    propertyName: 'Al-Husun Contemporary Loft', lastMessage: 'When can we schedule a viewing?',
    timestamp: 'Monday', isOnline: true, isUnread: true, tab: 'Hosting'),
  _Conversation(id: '5', name: 'Sara Mansour', avatarInitials: 'SM',
    propertyName: 'University District Studio', lastMessage: 'Is the price negotiable?',
    timestamp: '2wk ago', isOnline: false, isArchived: true, tab: 'Hosting'),
];

// ─── MESSAGES SCREEN ──────────────────────────────────────────
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  String _activeTab    = 'Buying';  // 'Buying' | 'Hosting'
  String _activeFilter = 'All';     // 'All' | 'Archived' | 'Unread'
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  List<_Conversation> get _filtered {
    return _dummyConversations.where((c) {
      if (c.tab != _activeTab) return false;
      if (_activeFilter == 'Archived' && !c.isArchived) return false;
      if (_activeFilter == 'Unread' && !c.isUnread) return false;
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return c.name.toLowerCase().contains(q) ||
               c.propertyName.toLowerCase().contains(q) ||
               c.lastMessage.toLowerCase().contains(q);
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final conversations = _filtered;

    return SafeArea(
      child: Column(
        children: [
          // ── Header ─────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                const Expanded(
                  child: Text('Messages', style: TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w800, color: _kText)),
                ),
                Container(
                  width: 38, height: 38,
                  decoration: BoxDecoration(
                    color: _kSurface, borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _kBorder)),
                  child: const Icon(Icons.tune_rounded, color: _kMuted, size: 18)),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Buying / Hosting toggle ────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F2F2),
                borderRadius: BorderRadius.circular(30)),
              child: Row(
                children: ['Buying', 'Hosting'].map((tab) {
                  final active = _activeTab == tab;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() { _activeTab = tab; _activeFilter = 'All'; }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: active ? _kDarkRed : Colors.transparent,
                          borderRadius: BorderRadius.circular(26)),
                        child: Center(
                          child: Text(tab, style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700,
                            color: active ? Colors.white : _kMuted))),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // ── Search bar ─────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              decoration: BoxDecoration(
                color: _kSurface, borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _kBorder)),
              child: TextField(
                controller: _searchCtrl,
                style: const TextStyle(color: _kText, fontSize: 14),
                onChanged: (v) => setState(() => _searchQuery = v),
                decoration: const InputDecoration(
                  hintText: 'Search conversations...',
                  hintStyle: TextStyle(color: _kMuted, fontSize: 14),
                  prefixIcon: Icon(Icons.search_rounded, color: _kMuted, size: 20),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 14)),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Filter chips ───────────────────────────────────
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: ['All', 'Archived', 'Unread'].map((f) {
                final active = _activeFilter == f;
                return GestureDetector(
                  onTap: () => setState(() => _activeFilter = f),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                    decoration: BoxDecoration(
                      color: active
                          ? (f == 'All' ? _kPink : _kDarkRed.withOpacity(0.12))
                          : _kSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: active ? _kDarkRed.withOpacity(0.3) : _kBorder)),
                    child: Text(f, style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600,
                      color: active ? _kDarkRed : _kMuted)),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),

          // ── Conversation list or empty state ───────────────
          Expanded(
            child: conversations.isEmpty
                ? _EmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    itemCount: conversations.length,
                    itemBuilder: (context, i) => _ConversationTile(
                      conversation: conversations[i],
                      onTap: () => context.push('/chat/${conversations[i].id}'),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── CONVERSATION TILE ────────────────────────────────────────
class _ConversationTile extends StatelessWidget {
  final _Conversation conversation;
  final VoidCallback onTap;

  const _ConversationTile({required this.conversation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = conversation;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _kSurface, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _kBorder)),
        child: Row(
          children: [
            // ── Avatar with online dot ──────────────────────
            Stack(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: _kDarkRed.withOpacity(0.12),
                  child: Text(c.avatarInitials, style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w800, color: _kDarkRed)),
                ),
                if (c.isOnline)
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      width: 12, height: 12,
                      decoration: BoxDecoration(
                        color: _kGreen, shape: BoxShape.circle,
                        border: Border.all(color: _kSurface, width: 2)))),
              ],
            ),
            const SizedBox(width: 12),

            // ── Name + property + message ──────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(c.name, style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w700, color: _kText)),
                      Text(c.timestamp, style: const TextStyle(
                        fontSize: 11, color: _kMuted)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(c.propertyName, style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600, color: _kDarkRed)),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: Text(c.lastMessage,
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12, color: _kTextSub,
                            fontWeight: c.isUnread ? FontWeight.w600 : FontWeight.normal)),
                      ),
                      if (c.isUnread) ...[
                        const SizedBox(width: 8),
                        Container(
                          width: 8, height: 8,
                          decoration: const BoxDecoration(
                            color: _kDarkRed, shape: BoxShape.circle)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded, color: _kMuted, size: 18),
          ],
        ),
      ),
    );
  }
}

// ─── EMPTY STATE ──────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFF2F2F2), shape: BoxShape.circle),
            child: const Icon(Icons.chat_bubble_outline_rounded,
              color: _kMuted, size: 36)),
          const SizedBox(height: 20),
          const Text('Looking for something?', style: TextStyle(
            fontSize: 18, fontWeight: FontWeight.w700, color: _kText)),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Continue your search for luxury properties and contact owners directly to see your new messages here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: _kTextSub, height: 1.5)),
          ),
        ],
      ),
    );
  }
}
