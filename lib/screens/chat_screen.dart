import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';

// ─── COLORS ───────────────────────────────────────────────────
const Color _kBg        = Color(0xFFFAF8F6);
const Color _kSurface   = Color(0xFFFFFFFF);
const Color _kDarkRed   = Color(0xFF8B1A1A);
const Color _kText      = Color(0xFF1A1C1C);
const Color _kTextSub   = Color(0xFF9A9390);
const Color _kMuted     = Color(0xFF6B6560);
const Color _kBorder    = Color(0xFFEEECEB);
const Color _kBubbleSent    = Color(0xFF1A1C1C);
const Color _kBubbleRecv    = Color(0xFFEEECEB);

// ─── DUMMY PROPERTY DATA ─────────────────────────────────────
class _InquiryProperty {
  final String name;
  final String location;
  final String price;
  final String beds;
  final String baths;
  final String imageUrl;

  const _InquiryProperty({
    required this.name, required this.location, required this.price,
    required this.beds, required this.baths, required this.imageUrl,
  });
}

const _dummyProperty = _InquiryProperty(
  name: 'Penthouse at Abdali',
  location: 'Abdali District, Amman',
  price: '\$2,400,000',
  beds: '4',
  baths: '5',
  imageUrl: 'https://images.unsplash.com/photo-1613490493576-7fde63acd811?w=400&q=80',
);

// ─── CHAT SCREEN ─────────────────────────────────────────────
class ChatScreen extends StatefulWidget {
  final String id;
  const ChatScreen({super.key, required this.id});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl    = TextEditingController();
  final _scrollCtrl = ScrollController();

  // Current user ID — in real app read from JWT/storage
  static const _myUserId = 'user_me';

  // Firestore collection: chats/{chatId}/messages
  CollectionReference<Map<String, dynamic>> get _messagesRef =>
      FirebaseFirestore.instance
          .collection('chats')
          .doc(widget.id)
          .collection('messages');

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();

    await _messagesRef.add({
      'text': text,
      'senderId': _myUserId,
      'timestamp': FieldValue.serverTimestamp(),
    });

    // Scroll to bottom
    await Future.delayed(const Duration(milliseconds: 100));
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  String _formatTime(Timestamp? ts) {
    if (ts == null) return '';
    final dt = ts.toDate();
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m ${dt.hour < 12 ? 'AM' : 'PM'}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top bar ────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _kSurface,
                border: Border(bottom: BorderSide(color: _kBorder))),
              child: Row(children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: const Icon(Icons.arrow_back, color: _kDarkRed, size: 22)),
                const SizedBox(width: 12),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ahmad Khaled', style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800, color: _kText)),
                    Text(_dummyProperty.name + ' • ' + _dummyProperty.location.split(',').last.trim(),
                      style: const TextStyle(fontSize: 12, color: _kMuted)),
                  ])),
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: _kBorder, borderRadius: BorderRadius.circular(10)),
                  child: const Icon(Icons.tune_rounded, color: _kMuted, size: 18)),
              ]),
            ),

            // ── Messages ───────────────────────────────────────
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _messagesRef
                    .orderBy('timestamp', descending: false)
                    .snapshots(),
                builder: (context, snapshot) {
                  // Loading
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator(color: _kDarkRed));
                  }

                  final docs = snapshot.data?.docs ?? [];

                  return ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    itemCount: docs.length + 2, // +2 for date chip + inquiry card
                    itemBuilder: (context, i) {
                      // Index 0 → date chip
                      if (i == 0) return _DateChip(label: 'TODAY');

                      // Index 1 → active inquiry card
                      if (i == 1) return _ActiveInquiryCard(property: _dummyProperty);

                      final doc = docs[i - 2].data();
                      final isMine = doc['senderId'] == _myUserId;
                      final text = doc['text'] as String? ?? '';
                      final ts = doc['timestamp'] as Timestamp?;

                      return isMine
                          ? _SentBubble(text: text, time: _formatTime(ts))
                          : _ReceivedBubble(text: text, time: _formatTime(ts));
                    },
                  );
                },
              ),
            ),

            // ── Input bar ──────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: _kSurface,
                border: Border(top: BorderSide(color: _kBorder))),
              child: Row(children: [
                // + button
                GestureDetector(
                  onTap: () {},
                  child: Container(
                    width: 38, height: 38,
                    decoration: BoxDecoration(
                      color: _kBorder, shape: BoxShape.circle),
                    child: const Icon(Icons.add_rounded, color: _kMuted, size: 20))),
                const SizedBox(width: 10),

                // Text field
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: _kBg, borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: _kBorder)),
                    child: TextField(
                      controller: _msgCtrl,
                      style: const TextStyle(color: _kText, fontSize: 14),
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: TextStyle(color: _kMuted, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero),
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Send button
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    width: 42, height: 42,
                    decoration: const BoxDecoration(
                      color: _kDarkRed, shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_forward_rounded,
                      color: Colors.white, size: 20))),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── DATE CHIP ────────────────────────────────────────────────
class _DateChip extends StatelessWidget {
  final String label;
  const _DateChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: _kBorder, borderRadius: BorderRadius.circular(20)),
        child: Text(label, style: const TextStyle(
          fontSize: 11, fontWeight: FontWeight.w700,
          color: _kMuted, letterSpacing: 1)),
      ),
    );
  }
}

// ─── ACTIVE INQUIRY CARD ──────────────────────────────────────
class _ActiveInquiryCard extends StatelessWidget {
  final _InquiryProperty property;
  const _ActiveInquiryCard({required this.property});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _kSurface, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kBorder),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04),
          blurRadius: 12, offset: const Offset(0, 4))]),
      child: Row(children: [
        // Thumbnail
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(property.imageUrl,
            width: 64, height: 64, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 64, height: 64,
              color: _kBorder,
              child: const Icon(Icons.home_rounded, color: _kMuted)))),
        const SizedBox(width: 12),

        // Info
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('ACTIVE INQUIRY', style: TextStyle(
            fontSize: 9, fontWeight: FontWeight.w800,
            color: _kDarkRed, letterSpacing: 1.2)),
          const SizedBox(height: 4),
          Text(property.name, style: const TextStyle(
            fontSize: 14, fontWeight: FontWeight.w800, color: _kText)),
          const SizedBox(height: 2),
          Text('${property.price} • ${property.beds} beds • ${property.baths} baths',
            style: const TextStyle(fontSize: 11, color: _kMuted)),
        ])),

        const Icon(Icons.chevron_right_rounded, color: _kMuted, size: 20),
      ]),
    );
  }
}

// ─── RECEIVED BUBBLE (gray, left-aligned) ────────────────────
class _ReceivedBubble extends StatelessWidget {
  final String text;
  final String time;
  const _ReceivedBubble({required this.text, required this.time});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Avatar
          CircleAvatar(radius: 16,
            backgroundColor: _kDarkRed.withOpacity(0.12),
            child: const Icon(Icons.person_rounded, color: _kDarkRed, size: 16)),
          const SizedBox(width: 8),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.65),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: _kBubbleRecv,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18),
                    topRight: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                    bottomLeft: Radius.circular(4))),
                child: Text(text, style: const TextStyle(
                  fontSize: 14, color: _kText, height: 1.4))),
              const SizedBox(height: 4),
              Text(time, style: const TextStyle(fontSize: 10, color: _kMuted)),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── SENT BUBBLE (dark, right-aligned) ───────────────────────
class _SentBubble extends StatelessWidget {
  final String text;
  final String time;
  const _SentBubble({required this.text, required this.time});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.65),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: _kBubbleSent,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(4))),
            child: Text(text, style: const TextStyle(
              fontSize: 14, color: Colors.white, height: 1.4))),
          const SizedBox(height: 4),
          Text(time, style: const TextStyle(fontSize: 10, color: _kMuted)),
        ],
      ),
    );
  }
}
