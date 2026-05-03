import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/api_service.dart';
import '../main.dart' show languageProvider;

// ─── COLORS ───────────────────────────────────────────────────
const Color _kBg      = Color(0xFF0F0F0F);
const Color _kSurface = Color(0xFF1A1A1A);
const Color _kDarkRed = Color(0xFF8B1A1A);
const Color _kAmber   = Color(0xFFD4843A);
const Color _kText    = Color(0xFFF0EDE8);
const Color _kTextSub = Color(0xFF9A9390);
const Color _kMuted   = Color(0xFF6B6560);
const Color _kFieldBd = Color(0x14FFFFFF);
const Color _kFieldBg = Color(0x0AFFFFFF);
const Color _kGreen   = Color(0xFF4CAF7D);

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _editingName  = false;
  bool _editingPhone = false;
  bool _notificationsOn = true;

  final _nameCtrl  = TextEditingController(text: 'Ahmad Al-Hussein');
  final _phoneCtrl = TextEditingController(text: '+962 79 123 4567');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale   = ref.watch(languageProvider);
    final isArabic = locale.languageCode == 'ar';

    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Header ─────────────────────────────────────
              Text('Profile', style: const TextStyle(
                fontSize: 24, fontWeight: FontWeight.w800, color: _kText)),
              const SizedBox(height: 4),
              Text(isArabic ? 'إدارة حسابك' : 'Manage your account',
                style: const TextStyle(fontSize: 13, color: _kMuted)),
              const SizedBox(height: 28),

              // ── Avatar ─────────────────────────────────────
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: _kDarkRed.withOpacity(0.15),
                      child: const Icon(Icons.person_rounded, color: _kDarkRed, size: 52)),
                    Positioned(
                      bottom: 0, right: 0,
                      child: Container(
                        width: 30, height: 30,
                        decoration: BoxDecoration(
                          color: _kDarkRed, shape: BoxShape.circle,
                          border: Border.all(color: _kBg, width: 2)),
                        child: const Icon(Icons.edit_rounded, color: Colors.white, size: 14))),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Center(child: Text(_nameCtrl.text, style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.w800, color: _kText))),
              const SizedBox(height: 4),
              Center(child: Text(_phoneCtrl.text,
                style: const TextStyle(fontSize: 13, color: _kTextSub))),
              const SizedBox(height: 28),

              // ── Editable fields ────────────────────────────
              _SectionLabel(isArabic ? 'المعلومات الشخصية' : 'PERSONAL INFO'),
              const SizedBox(height: 12),

              _EditableField(
                label: isArabic ? 'الاسم الكامل' : 'Full Name',
                controller: _nameCtrl,
                isEditing: _editingName,
                onEditTap: () => setState(() {
                  _editingName = !_editingName;
                  if (!_editingName) setState(() {}); // refresh avatar name
                }),
              ),
              const SizedBox(height: 12),
              _EditableField(
                label: isArabic ? 'رقم الهاتف' : 'Phone',
                controller: _phoneCtrl,
                isEditing: _editingPhone,
                keyboardType: TextInputType.phone,
                onEditTap: () => setState(() => _editingPhone = !_editingPhone),
              ),
              const SizedBox(height: 28),

              // ── Settings ───────────────────────────────────
              _SectionLabel(isArabic ? 'الإعدادات' : 'SETTINGS'),
              const SizedBox(height: 12),

              Container(
                decoration: BoxDecoration(
                  color: _kSurface, borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _kFieldBd)),
                child: Column(children: [

                  // Notifications toggle
                  _SettingTile(
                    icon: Icons.notifications_outlined,
                    title: isArabic ? 'الإشعارات' : 'Notifications',
                    trailing: Switch(
                      value: _notificationsOn,
                      onChanged: (v) => setState(() => _notificationsOn = v),
                      activeColor: _kDarkRed,
                      inactiveThumbColor: _kMuted,
                      inactiveTrackColor: _kFieldBg),
                  ),
                  _divider(),

                  // ── Language toggle ──────────────────────
                  _SettingTile(
                    icon: Icons.language_rounded,
                    iconColor: _kDarkRed,
                    title: isArabic ? 'اللغة' : 'Language',
                    trailing: GestureDetector(
                      onTap: () => ref.read(languageProvider.notifier).toggle(),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: _kDarkRed.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _kDarkRed.withOpacity(0.3))),
                        child: Text(
                          // Show OPPOSITE language as the action label
                          isArabic ? 'English' : 'العربية',
                          style: const TextStyle(
                            color: _kDarkRed, fontSize: 13,
                            fontWeight: FontWeight.w700)))),
                  ),
                  _divider(),

                  // Support
                  _SettingTile(
                    icon: Icons.support_agent_rounded,
                    title: isArabic ? 'الدعم' : 'Support',
                    trailing: const Icon(Icons.chevron_right_rounded, color: _kMuted, size: 18),
                    onTap: () => context.push('/support'),
                  ),
                ]),
              ),
              const SizedBox(height: 28),

              // ── Log Out ────────────────────────────────────
              GestureDetector(
                onTap: () async {
                  await clearToken();
                  if (context.mounted) context.go('/login');
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: _kDarkRed.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _kDarkRed.withOpacity(0.3))),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Icon(Icons.logout_rounded, color: _kDarkRed, size: 18),
                    const SizedBox(width: 8),
                    Text(isArabic ? 'تسجيل الخروج' : 'Log Out',
                      style: const TextStyle(
                        color: _kDarkRed, fontSize: 15, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── EDITABLE FIELD ───────────────────────────────────────────
class _EditableField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final bool isEditing;
  final VoidCallback onEditTap;
  final TextInputType keyboardType;

  const _EditableField({
    required this.label,
    required this.controller,
    required this.isEditing,
    required this.onEditTap,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: _kSurface, borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isEditing ? _kDarkRed.withOpacity(0.5) : _kFieldBd,
          width: isEditing ? 1.5 : 1)),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 10),
          Text(label, style: const TextStyle(
            fontSize: 10, fontWeight: FontWeight.w700,
            letterSpacing: 1, color: _kMuted)),
          const SizedBox(height: 4),
          isEditing
              ? TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  autofocus: true,
                  style: const TextStyle(color: _kText, fontSize: 15, fontWeight: FontWeight.w600),
                  decoration: const InputDecoration(
                    border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero))
              : Text(controller.text, style: const TextStyle(
                  color: _kText, fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
        ])),
        GestureDetector(
          onTap: onEditTap,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isEditing ? _kDarkRed : _kFieldBg,
              borderRadius: BorderRadius.circular(8)),
            child: Icon(
              isEditing ? Icons.check_rounded : Icons.edit_rounded,
              color: isEditing ? Colors.white : _kMuted, size: 16))),
      ]),
    );
  }
}

// ─── SECTION LABEL ────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);
  @override
  Widget build(BuildContext context) => Text(text.toUpperCase(),
    style: const TextStyle(
      fontSize: 10, fontWeight: FontWeight.w700,
      letterSpacing: 1.5, color: _kMuted));
}

// ─── SETTING TILE ─────────────────────────────────────────────
class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget trailing;
  final VoidCallback? onTap;
  final Color? iconColor;

  const _SettingTile({
    required this.icon, required this.title, required this.trailing,
    this.onTap, this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Container(width: 36, height: 36,
            decoration: BoxDecoration(
              color: (iconColor ?? _kMuted).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: iconColor ?? _kMuted, size: 18)),
          const SizedBox(width: 14),
          Expanded(child: Text(title, style: const TextStyle(
            fontSize: 14, fontWeight: FontWeight.w600, color: _kText))),
          trailing,
        ]),
      ),
    );
  }
}

Widget _divider() => const Divider(height: 1, color: Color(0x14FFFFFF), indent: 52);
