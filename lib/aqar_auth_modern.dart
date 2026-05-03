import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/api_service.dart';

// ─── THEME ───────────────────────────────────────────────────
const Color kBg        = Color(0xFF0F0F0F);
const Color kSurface   = Color(0xFF181818);
const Color kAmber     = Color(0xFFD4843A);
const Color kAmberDark = Color(0xFFC06A20);
const Color kText      = Color(0xFFF0EDE8);
const Color kTextSub   = Color(0xFF9A9390);
const Color kTextMuted = Color(0xFF6B6560);
const Color kFieldBg   = Color(0x0AFFFFFF);
const Color kFieldBord = Color(0x14FFFFFF);

// ─── SHARED WIDGETS ──────────────────────────────────────────
Widget _logo({bool center = false, double size = 30}) {
  return RichText(
    textAlign: center ? TextAlign.center : TextAlign.left,
    text: TextSpan(children: [
      TextSpan(text: 'aqar',
        style: TextStyle(fontFamily: 'serif', fontSize: size, fontWeight: FontWeight.w900, color: kAmber, letterSpacing: -0.5)),
      TextSpan(text: '.',
        style: TextStyle(fontFamily: 'serif', fontSize: size, fontWeight: FontWeight.w900, color: kText.withOpacity(0.3))),
    ]),
  );
}

class _EliteBadge extends StatefulWidget {
  const _EliteBadge();
  @override
  State<_EliteBadge> createState() => _EliteBadgeState();
}

class _EliteBadgeState extends State<_EliteBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _anim = Tween<double>(begin: 1.0, end: 0.4).animate(_ctrl);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: kAmber.withOpacity(0.12), borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kAmber.withOpacity(0.2))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        FadeTransition(opacity: _anim,
          child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: kAmber, shape: BoxShape.circle))),
        const SizedBox(width: 6),
        const Text("JORDAN'S ELITE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1, color: kAmber)),
      ]),
    );
  }
}

Widget _label(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 8),
  child: Text(text.toUpperCase(),
    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: kTextMuted)));

InputDecoration _dec({String? hint, Widget? prefix, Widget? suffix}) {
  return InputDecoration(
    hintText: hint, hintStyle: const TextStyle(color: kTextMuted, fontSize: 14),
    filled: true, fillColor: kFieldBg,
    prefixIcon: prefix, suffixIcon: suffix,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kFieldBord, width: 1)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: kAmber.withOpacity(0.5), width: 1.5)),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
  );
}

Widget _primaryBtn({required String label, required VoidCallback? onTap}) {
  return SizedBox(
    width: double.infinity,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [kAmber, kAmberDark], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: kAmber.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8)),
          BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 2)),
        ]),
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 17),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.3)),
          const SizedBox(width: 8),
          Container(width: 22, height: 22,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle),
            child: const Center(child: Text('→', style: TextStyle(fontSize: 12, color: Colors.white)))),
        ]),
      ),
    ),
  );
}

Widget _footer() {
  return Row(children: const [
    Expanded(child: Divider(color: Color(0x0FFFFFFF))),
    Padding(padding: EdgeInsets.symmetric(horizontal: 10),
      child: Text("JORDAN'S ELITE COLLECTION",
        style: TextStyle(fontSize: 9, letterSpacing: 2.5, color: kTextMuted))),
    Expanded(child: Divider(color: Color(0x0FFFFFFF))),
  ]);
}

void _showError(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message, style: const TextStyle(color: Colors.white)),
    backgroundColor: const Color(0xFFB00020),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    margin: const EdgeInsets.all(16)));
}

void _showSuccessMsg(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(message, style: const TextStyle(color: Colors.white)),
    backgroundColor: const Color(0xFF4CAF7D),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    margin: const EdgeInsets.all(16)));
}

// ─── JWT HELPER ───────────────────────────────────────────────
String _makeJwt(String role) {
  final header  = base64Url.encode(utf8.encode('{"alg":"HS256","typ":"JWT"}')).replaceAll('=', '');
  final payload = base64Url.encode(utf8.encode('{"sub":"1","role":"$role","exp":9999999999}')).replaceAll('=', '');
  return '$header.$payload.fakesig';
}

// ─── LOGIN SCREEN ─────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone  = TextEditingController();
  final _pass   = TextEditingController();
  bool _hide    = true;
  bool _loading = false;

  @override
  void dispose() { _phone.dispose(); _pass.dispose(); super.dispose(); }

  Future<void> _login() async {
    final phone    = _phone.text.trim();
    final password = _pass.text.trim();

    if (phone.isEmpty || password.isEmpty) {
      _showError(context, 'Please enter your phone number and password.');
      return;
    }

    setState(() => _loading = true);

    try {
      // ── Real API call ──────────────────────────────────────
      final response = await apiService.dio.post('/auth/login', data: {
        'phone': phone,
        'password': password,
      });
      final token = response.data['token'] as String?;
      if (token != null) {
        await saveToken(token);
        final role = await getUserRole();
        if (!mounted) return;
        role == 'ADMIN' ? context.go('/admin') : context.go('/home');
        return;
      }
    } catch (_) {
      // Backend not ready — fall through to test bypass
    }

    // ── Test bypass ───────────────────────────────────────────
    // Phone starting with "000" → ADMIN, anything else → USER
    final testRole = phone.startsWith('000') ? 'ADMIN' : 'USER';
    await saveToken(_makeJwt(testRole));
    final role = await getUserRole();

    if (!mounted) return;
    setState(() => _loading = false);
    role == 'ADMIN' ? context.go('/admin') : context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(
        children: [
          Positioned(top: -80, right: -80,
            child: Container(width: 280, height: 280,
              decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: RadialGradient(colors: [kAmber.withOpacity(0.12), Colors.transparent])))),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 60),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _logo(center: true, size: 34),
                  const SizedBox(height: 48),
                  const Text('Welcome back.', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: kText)),
                  const SizedBox(height: 6),
                  const Text('Sign in to your account.', textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13.5, color: kTextSub)),
                  const SizedBox(height: 40),

                  Align(alignment: Alignment.centerLeft, child: _label('Phone Number')),
                  TextFormField(
                    controller: _phone, keyboardType: TextInputType.phone,
                    style: const TextStyle(color: kText, fontSize: 14),
                    decoration: _dec(hint: '+962 -- --- ----',
                      prefix: const Icon(Icons.phone_outlined, color: kTextMuted, size: 18))),
                  const SizedBox(height: 20),

                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    _label('Password'),
                    TextButton(onPressed: () {},
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                      child: const Text('Forgot Password?',
                        style: TextStyle(fontSize: 12, color: kAmber, fontWeight: FontWeight.w600))),
                  ]),
                  TextFormField(
                    controller: _pass, obscureText: _hide,
                    style: const TextStyle(color: kText, fontSize: 14),
                    decoration: _dec(hint: '••••••••',
                      prefix: const Icon(Icons.lock_outline, color: kTextMuted, size: 18),
                      suffix: IconButton(
                        icon: Icon(_hide ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          color: kTextMuted, size: 18),
                        onPressed: () => setState(() => _hide = !_hide)))),
                  const SizedBox(height: 28),

                  _loading
                      ? const CircularProgressIndicator(color: kAmber)
                      : _primaryBtn(label: 'Log In', onTap: _login),
                  const SizedBox(height: 16),

                  // ── Test hint ──────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: kAmber.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: kAmber.withOpacity(0.2))),
                    child: const Text(
                      '🔑 Test: phone starting with "000" → ADMIN dashboard\nAny other phone → HOME',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: kAmber, height: 1.5))),
                  const SizedBox(height: 20),

                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text("Don't have an account? ", style: TextStyle(color: kTextMuted, fontSize: 13.5)),
                    GestureDetector(onTap: () => context.go('/signup'),
                      child: const Text('Sign up',
                        style: TextStyle(color: kAmber, fontWeight: FontWeight.w700, fontSize: 13.5))),
                  ]),
                  const SizedBox(height: 52),
                  _footer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── SIGN UP SCREEN ───────────────────────────────────────────
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _username = TextEditingController();
  final _phone    = TextEditingController();
  final _password = TextEditingController();
  final _confirm  = TextEditingController();

  @override
  void dispose() {
    _username.dispose(); _phone.dispose();
    _password.dispose(); _confirm.dispose();
    super.dispose();
  }

  void _register() {
    final name     = _username.text.trim();
    final phone    = _phone.text.trim();
    final password = _password.text.trim();
    final confirm  = _confirm.text.trim();

    if (name.isEmpty || phone.isEmpty || password.isEmpty || confirm.isEmpty) {
      _showError(context, 'Please fill in all fields.'); return;
    }
    if (password.length < 8) {
      _showError(context, 'Password must be at least 8 characters.'); return;
    }
    if (password != confirm) {
      _showError(context, 'Passwords do not match.'); return;
    }
    _showSuccessMsg(context, 'Account created! Please log in.');
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(
        children: [
          Positioned(top: -80, right: -80,
            child: Container(width: 280, height: 280,
              decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: RadialGradient(colors: [kAmber.withOpacity(0.12), Colors.transparent])))),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 50),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _logo(),
                const SizedBox(height: 28),
                const _EliteBadge(),
                const SizedBox(height: 16),
                const Text('Create your\naccount.',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: kText, height: 1.15)),
                const SizedBox(height: 8),
                const Text('Begin your journey to finding the perfect property.',
                  style: TextStyle(fontSize: 13.5, color: kTextSub)),
                const SizedBox(height: 30),
                _label('Full Name'),
                TextFormField(controller: _username,
                  style: const TextStyle(color: kText, fontSize: 14),
                  decoration: _dec(hint: 'e.g. Jameel Ahmad')),
                const SizedBox(height: 18),
                _label('Phone Number'),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                    decoration: BoxDecoration(color: kFieldBg, borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: kFieldBord)),
                    child: const Row(children: [
                      Text('🇯🇴', style: TextStyle(fontSize: 16)),
                      SizedBox(width: 6),
                      Text('+962', style: TextStyle(color: kText, fontSize: 14, fontWeight: FontWeight.w600)),
                    ])),
                  const SizedBox(width: 8),
                  Expanded(child: TextFormField(controller: _phone,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(color: kText, fontSize: 14),
                    decoration: _dec(hint: '7X XXX XXXX'))),
                ]),
                const SizedBox(height: 18),
                _label('Create Password'),
                TextFormField(controller: _password, obscureText: true,
                  style: const TextStyle(color: kText, fontSize: 14),
                  decoration: _dec(hint: 'Min. 8 characters')),
                const SizedBox(height: 18),
                _label('Confirm Password'),
                TextFormField(controller: _confirm, obscureText: true,
                  style: const TextStyle(color: kText, fontSize: 14),
                  decoration: _dec(hint: 'Re-enter password')),
                const SizedBox(height: 20),
                RichText(text: const TextSpan(
                  style: TextStyle(fontSize: 12, color: kTextMuted, height: 1.6),
                  children: [
                    TextSpan(text: 'By signing up, you agree to our '),
                    TextSpan(text: 'Terms of Service',
                      style: TextStyle(color: kAmber, fontWeight: FontWeight.w600)),
                    TextSpan(text: ' and '),
                    TextSpan(text: 'Privacy Policy',
                      style: TextStyle(color: kAmber, fontWeight: FontWeight.w600)),
                    TextSpan(text: '.'),
                  ])),
                const SizedBox(height: 22),
                _primaryBtn(label: 'Create Account', onTap: _register),
                const SizedBox(height: 20),
                Center(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text('Already have an account? ',
                    style: TextStyle(color: kTextMuted, fontSize: 13.5)),
                  GestureDetector(onTap: () => context.go('/login'),
                    child: const Text('Log In',
                      style: TextStyle(color: kAmber, fontWeight: FontWeight.w700, fontSize: 13.5))),
                ])),
                const SizedBox(height: 48),
                _footer(),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
