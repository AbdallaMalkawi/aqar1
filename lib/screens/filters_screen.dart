import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';

// ─── COLORS ───────────────────────────────────────────────────
const Color _kBg      = Color(0xFF0F0F0F);
const Color _kSurface = Color(0xFF1A1A1A);
const Color _kDarkRed = Color(0xFF8B1A1A);
const Color _kText    = Color(0xFFF0EDE8);
const Color _kTextSub = Color(0xFF9A9390);
const Color _kMuted   = Color(0xFF6B6560);
const Color _kFieldBg = Color(0x0AFFFFFF);
const Color _kFieldBd = Color(0x14FFFFFF);

// ─── FILTERS SCREEN ───────────────────────────────────────────
class FiltersScreen extends StatefulWidget {
  const FiltersScreen({super.key});

  @override
  State<FiltersScreen> createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<FiltersScreen> {
  // ── State ──────────────────────────────────────────────────
  bool _isRent = true; // true = Rent, false = Sell
  final _minPrice = TextEditingController();
  final _maxPrice = TextEditingController();
  String _propertyType = 'Apartment';
  int _bedrooms = 1;
  int _bathrooms = 1;
  final Set<String> _amenities = {};
  bool _loading = false;

  final List<String> _amenityOptions = [
    'Furnished', 'Garden', 'Parking', 'Balcony',
  ];

  final List<Map<String, dynamic>> _propertyTypes = [
    {'label': 'Apartment', 'icon': Icons.apartment_rounded},
    {'label': 'House',     'icon': Icons.house_rounded},
    {'label': 'Studio',    'icon': Icons.single_bed_rounded},
    {'label': 'Villa',     'icon': Icons.villa_rounded},
    {'label': 'Office',    'icon': Icons.business_rounded},
    {'label': 'Land',      'icon': Icons.landscape_rounded},
  ];

  @override
  void dispose() {
    _minPrice.dispose();
    _maxPrice.dispose();
    super.dispose();
  }

  // ─── CLEAR ALL ─────────────────────────────────────────────
  void _clearAll() {
    setState(() {
      _isRent = true;
      _minPrice.clear();
      _maxPrice.clear();
      _propertyType = 'Apartment';
      _bedrooms = 1;
      _bathrooms = 1;
      _amenities.clear();
    });
  }

  // ─── SHOW RESULTS — GET /api/search/filter ─────────────────
  Future<void> _showResults() async {
    setState(() => _loading = true);

    try {
      final response = await apiService.dio.get(
        '/search/filter',
        queryParameters: {
          'type': _isRent ? 'rent' : 'sell',
          if (_minPrice.text.isNotEmpty) 'minPrice': _minPrice.text,
          if (_maxPrice.text.isNotEmpty) 'maxPrice': _maxPrice.text,
          'propertyType': _propertyType,
          'bedrooms': _bedrooms,
          'bathrooms': _bathrooms,
          if (_amenities.isNotEmpty) 'amenities': _amenities.join(','),
        },
      );

      if (mounted) {
        // Navigate to map with results as extra
        context.push('/map', extra: response.data);
      }
    } on DioException catch (_) {
      // Until backend is ready — just navigate to map
      if (mounted) context.push('/map');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kBg,
        foregroundColor: _kText,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: const Icon(Icons.arrow_back, color: _kText),
        ),
        title: const Text('Filters', style: TextStyle(
          color: _kText, fontSize: 18, fontWeight: FontWeight.w700)),
        actions: [
          TextButton(
            onPressed: _clearAll,
            child: const Text('CLEAR ALL', style: TextStyle(
              color: _kDarkRed, fontSize: 12,
              fontWeight: FontWeight.w700, letterSpacing: 0.8)),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── 1. Rent / Sell toggle ─────────────────────────
            _SectionLabel('Looking to'),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: _kSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _kFieldBd),
              ),
              child: Row(
                children: [
                  _ToggleTab(label: 'Rent', active: _isRent,
                    onTap: () => setState(() => _isRent = true)),
                  _ToggleTab(label: 'Buy', active: !_isRent,
                    onTap: () => setState(() => _isRent = false)),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // ── 2. Price range ────────────────────────────────
            _SectionLabel('Price Range (JOD)'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _PriceField(
                    controller: _minPrice,
                    hint: 'Min',
                    prefix: 'JOD',
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('—', style: TextStyle(color: _kMuted, fontSize: 18)),
                ),
                Expanded(
                  child: _PriceField(
                    controller: _maxPrice,
                    hint: 'Max',
                    prefix: 'JOD',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // ── 3. Property type grid ─────────────────────────
            _SectionLabel('Property Type'),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.2,
              children: _propertyTypes.map((t) {
                final active = t['label'] == _propertyType;
                return GestureDetector(
                  onTap: () => setState(() => _propertyType = t['label']),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: active ? _kDarkRed.withOpacity(0.12) : _kSurface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: active ? _kDarkRed : _kFieldBd,
                        width: active ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(t['icon'] as IconData,
                          color: active ? _kDarkRed : _kMuted, size: 28),
                        const SizedBox(height: 6),
                        Text(t['label'] as String, style: TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w600,
                          color: active ? _kDarkRed : _kTextSub)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),

            // ── 4. Bedrooms counter ───────────────────────────
            _SectionLabel('Bedrooms'),
            const SizedBox(height: 10),
            _Counter(
              value: _bedrooms,
              onDecrement: () { if (_bedrooms > 0) setState(() => _bedrooms--); },
              onIncrement: () => setState(() => _bedrooms++),
            ),
            const SizedBox(height: 28),

            // ── 5. Bathrooms counter ──────────────────────────
            _SectionLabel('Bathrooms'),
            const SizedBox(height: 10),
            _Counter(
              value: _bathrooms,
              onDecrement: () { if (_bathrooms > 0) setState(() => _bathrooms--); },
              onIncrement: () => setState(() => _bathrooms++),
            ),
            const SizedBox(height: 28),

            // ── 6. Features & Amenities ───────────────────────
            _SectionLabel('Features & Amenities'),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: _kSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _kFieldBd),
              ),
              child: Column(
                children: _amenityOptions.asMap().entries.map((e) {
                  final i = e.key;
                  final label = e.value;
                  final checked = _amenities.contains(label);
                  return Column(
                    children: [
                      GestureDetector(
                        onTap: () => setState(() {
                          checked ? _amenities.remove(label) : _amenities.add(label);
                        }),
                        child: Container(
                          color: Colors.transparent,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              // Icon per amenity
                              Icon(_amenityIcon(label), color: checked ? _kDarkRed : _kMuted, size: 20),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(label, style: TextStyle(
                                  color: checked ? _kText : _kTextSub,
                                  fontSize: 14, fontWeight: FontWeight.w500)),
                              ),
                              // Checkbox
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                width: 22, height: 22,
                                decoration: BoxDecoration(
                                  color: checked ? _kDarkRed : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: checked ? _kDarkRed : _kMuted, width: 1.5),
                                ),
                                child: checked
                                    ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (i < _amenityOptions.length - 1)
                        const Divider(height: 1, color: _kFieldBd, indent: 16, endIndent: 16),
                    ],
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),

      // ── SHOW RESULTS button ─────────────────────────────────
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        decoration: BoxDecoration(
          color: _kSurface,
          border: Border(top: BorderSide(color: _kFieldBd)),
        ),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _loading ? null : _showResults,
            style: ElevatedButton.styleFrom(
              backgroundColor: _kDarkRed,
              disabledBackgroundColor: _kDarkRed.withOpacity(0.5),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: _loading
                ? const SizedBox(width: 22, height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('SHOW RESULTS', style: TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w800,
                    color: Colors.white, letterSpacing: 1)),
          ),
        ),
      ),
    );
  }

  IconData _amenityIcon(String label) {
    switch (label) {
      case 'Furnished': return Icons.chair_rounded;
      case 'Garden':    return Icons.yard_rounded;
      case 'Parking':   return Icons.local_parking_rounded;
      case 'Balcony':   return Icons.balcony_rounded;
      default:          return Icons.check_circle_outline_rounded;
    }
  }
}

// ─── SECTION LABEL ────────────────────────────────────────────
class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text.toUpperCase(), style: const TextStyle(
      fontSize: 11, fontWeight: FontWeight.w700,
      letterSpacing: 1.5, color: _kMuted));
  }
}

// ─── RENT / SELL TOGGLE TAB ───────────────────────────────────
class _ToggleTab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ToggleTab({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? _kDarkRed : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(label, style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700,
              color: active ? Colors.white : _kMuted)),
          ),
        ),
      ),
    );
  }
}

// ─── PRICE FIELD ──────────────────────────────────────────────
class _PriceField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final String prefix;
  const _PriceField({required this.controller, required this.hint, required this.prefix});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: _kFieldBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kFieldBd),
      ),
      child: Row(
        children: [
          Text(prefix, style: const TextStyle(color: _kMuted, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: _kText, fontSize: 14),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: _kMuted, fontSize: 14),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── COUNTER ──────────────────────────────────────────────────
class _Counter extends StatelessWidget {
  final int value;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  const _Counter({required this.value, required this.onDecrement, required this.onIncrement});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kFieldBd),
      ),
      child: Row(
        children: [
          // Decrement
          GestureDetector(
            onTap: onDecrement,
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: _kFieldBg,
                shape: BoxShape.circle,
                border: Border.all(color: _kFieldBd),
              ),
              child: const Icon(Icons.remove_rounded, color: _kText, size: 18),
            ),
          ),
          // Value
          Expanded(
            child: Center(
              child: Text('$value', style: const TextStyle(
                color: _kText, fontSize: 20, fontWeight: FontWeight.w700)),
            ),
          ),
          // Increment
          GestureDetector(
            onTap: onIncrement,
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: _kDarkRed,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
