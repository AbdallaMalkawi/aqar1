import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:dio/dio.dart';
import '../services/api_service.dart';
import 'dart:io';

// ─── COLORS ───────────────────────────────────────────────────
const Color _kBg        = Color(0xFFFAF9F8);
const Color _kSurface   = Color(0xFFFFFFFF);
const Color _kPrimary   = Color(0xFF8B1A1A);
const Color _kPrimaryLt = Color(0xFFB45E35);
const Color _kText      = Color(0xFF1A1C1C);
const Color _kTextSub   = Color(0xFF55433C);
const Color _kMuted     = Color(0xFF8C8C8C);
const Color _kFieldBg   = Color(0xFFF4F3F2);
const Color _kBorder    = Color(0xFFDBC1B7);
const Color _kTeal      = Color(0xFF008389);
const Color _kGreen     = Color(0xFF4CAF7D);
const Color _kRed       = Color(0xFFB00020);

// ─── RIVERPOD STATE ───────────────────────────────────────────
class PostPropertyState {
  final String propertyType;
  final String listingType;
  final int bedrooms;
  final int bathrooms;
  final String area;
  final String city;
  final double? lat;
  final double? lng;
  final Map<String, bool> amenities;
  final String price;
  final String frequency;
  final int minStay;
  final Set<String> included;
  final List<File> photos;
  final Set<String> nearbyPois; // ← NEW

  const PostPropertyState({
    this.propertyType = 'Apartment',
    this.listingType = 'Rent',
    this.bedrooms = 1,
    this.bathrooms = 1,
    this.area = '',
    this.city = '',
    this.lat,
    this.lng,
    this.amenities = const {
      'WiFi': false, 'Furnished': false, 'Garden': false,
      'Parking': false, 'Balcony': false, 'Elevator': false, 'Air Conditioning': false,
    },
    this.price = '',
    this.frequency = 'Per Month',
    this.minStay = 1,
    this.included = const {},
    this.photos = const [],
    this.nearbyPois = const {},
  });

  PostPropertyState copyWith({
    String? propertyType, String? listingType,
    int? bedrooms, int? bathrooms, String? area, String? city,
    double? lat, double? lng,
    Map<String, bool>? amenities,
    String? price, String? frequency, int? minStay, Set<String>? included,
    List<File>? photos,
    Set<String>? nearbyPois,
  }) {
    return PostPropertyState(
      propertyType: propertyType ?? this.propertyType,
      listingType: listingType ?? this.listingType,
      bedrooms: bedrooms ?? this.bedrooms,
      bathrooms: bathrooms ?? this.bathrooms,
      area: area ?? this.area,
      city: city ?? this.city,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      amenities: amenities ?? this.amenities,
      price: price ?? this.price,
      frequency: frequency ?? this.frequency,
      minStay: minStay ?? this.minStay,
      included: included ?? this.included,
      photos: photos ?? this.photos,
      nearbyPois: nearbyPois ?? this.nearbyPois,
    );
  }
}

class PostPropertyNotifier extends StateNotifier<PostPropertyState> {
  PostPropertyNotifier() : super(const PostPropertyState());

  void setPropertyType(String v)           => state = state.copyWith(propertyType: v);
  void setListingType(String v)            => state = state.copyWith(listingType: v);
  void setBedrooms(int v)                  => state = state.copyWith(bedrooms: v);
  void setBathrooms(int v)                 => state = state.copyWith(bathrooms: v);
  void setArea(String v)                   => state = state.copyWith(area: v);
  void setCity(String v)                   => state = state.copyWith(city: v);
  void setLocation(double lat, double lng) => state = state.copyWith(lat: lat, lng: lng);
  void setPrice(String v)                  => state = state.copyWith(price: v);
  void setFrequency(String v)              => state = state.copyWith(frequency: v);
  void setMinStay(int v)                   => state = state.copyWith(minStay: v);
  void setPhotos(List<File> v)             => state = state.copyWith(photos: v);

  void toggleAmenity(String key) {
    final updated = Map<String, bool>.from(state.amenities);
    updated[key] = !(updated[key] ?? false);
    state = state.copyWith(amenities: updated);
  }

  void toggleIncluded(String item) {
    final updated = Set<String>.from(state.included);
    updated.contains(item) ? updated.remove(item) : updated.add(item);
    state = state.copyWith(included: updated);
  }

  void togglePoi(String poi) {
    final updated = Set<String>.from(state.nearbyPois);
    updated.contains(poi) ? updated.remove(poi) : updated.add(poi);
    state = state.copyWith(nearbyPois: updated);
  }

  void reset() => state = const PostPropertyState();
}

final postPropertyProvider =
    StateNotifierProvider<PostPropertyNotifier, PostPropertyState>(
  (ref) => PostPropertyNotifier(),
);

// ─── STEP NAMES (8 steps now) ─────────────────────────────────
const List<String> _stepNames = [
  'Property Type',
  'Listing Type',
  'Property Details',
  'Core Amenities',
  'Pricing & Terms',
  'Visual Gallery',
  'Nearby Places',   // ← NEW Step 7
  'Review & Submit', // ← was Step 7, now Step 8
];

const int _totalSteps = 8;

// ─── POST SCREEN (Shell) ──────────────────────────────────────
class PostScreen extends ConsumerStatefulWidget {
  const PostScreen({super.key});

  @override
  ConsumerState<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends ConsumerState<PostScreen> {
  int _step = 0;
  bool _uploading = false;
  bool _showSuccess = false;

  void _back() { if (_step > 0) setState(() => _step--); }

  Future<void> _next() async {
    // Step 6 (index 5) — enforce 5 photo minimum + upload
    if (_step == 5) {
      final photos = ref.read(postPropertyProvider).photos;
      if (photos.length < 5) return;

      setState(() => _uploading = true);
      for (int i = 0; i < photos.length; i++) {
        try {
          final formData = FormData.fromMap({
            'image': await MultipartFile.fromFile(photos[i].path),
            'is_primary': i == 0,
          });
          await apiService.dio.post('/properties/draft/images', data: formData);
        } catch (_) {}
      }
      setState(() => _uploading = false);
    }

    if (_step < _totalSteps - 1) setState(() => _step++);
  }

  Widget _buildStep() {
    if (_showSuccess) return _SuccessScreen();
    switch (_step) {
      case 0: return _Step1PropertyType(onNext: _next);
      case 1: return const _Step2ListingType();
      case 2: return const _Step3Details();
      case 3: return const _Step4Amenities();
      case 4: return const _Step5Pricing();
      case 5: return const _Step6Gallery();
      case 6: return const _Step7NearbyPois();       // ← NEW
      case 7: return _Step8Review(onSubmit: _handleSubmit);
      default: return const SizedBox();
    }
  }

  Future<void> _handleSubmit() async {
    final s = ref.read(postPropertyProvider);
    try {
      await apiService.dio.post('/properties', data: {
        'title': s.city.isEmpty ? '${s.propertyType} listing' : '${s.propertyType} in ${s.city}',
        'description': '',
        'property_type': s.propertyType,
        'listing_type': s.listingType,
        'price': double.tryParse(s.price) ?? 0,
        'bedrooms': s.bedrooms,
        'bathrooms': s.bathrooms,
        'area_sqm': double.tryParse(s.area) ?? 0,
        'latitude': s.lat,
        'longitude': s.lng,
        'city': s.city,
        'amenities': s.amenities.entries.where((e) => e.value).map((e) => e.key).toList(),
        'nearby_pois': s.nearbyPois.toList(), // ← NEW
        'image_urls': [],
        'status': 'PENDING',
      });
    } catch (_) {}
    ref.read(postPropertyProvider.notifier).reset();
    setState(() => _showSuccess = true);
  }

  @override
  Widget build(BuildContext context) {
    final progress = (_step + 1) / _totalSteps;
    final photoCount = ref.watch(postPropertyProvider).photos.length;
    final nextDisabled = _step == 5 && photoCount < 5;

    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(children: [
                GestureDetector(onTap: _back,
                  child: const Icon(Icons.arrow_back, color: _kPrimary, size: 24)),
                const SizedBox(width: 16),
                const Text('Post Property', style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w800, color: _kText)),
              ]),
            ),
            const SizedBox(height: 16),

            // ── Progress bar ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('Step ${_step + 1} of $_totalSteps', style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600, color: _kMuted)),
                  Text(_stepNames[_step].toUpperCase(), style: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w800, color: _kPrimary, letterSpacing: 1)),
                ]),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: const Color(0xFFE4E2E0),
                    valueColor: const AlwaysStoppedAnimation<Color>(_kPrimary),
                    minHeight: 6)),
              ]),
            ),
            const SizedBox(height: 8),

            // ── Step content ───────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: _buildStep(),
              ),
            ),

            // ── Bottom buttons ─────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: const BoxDecoration(
                color: _kSurface,
                border: Border(top: BorderSide(color: Color(0xFFEAE8E6)))),
              child: Row(children: [
                // Back (hidden on step 4 — has Save Draft instead)
                if (_step > 0 && _step != 3) ...[
                  Expanded(
                    child: GestureDetector(
                      onTap: _back,
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE4E2E0),
                          borderRadius: BorderRadius.circular(30)),
                        child: const Center(child: Text('Back', style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700, color: _kText))))),
                  ),
                  const SizedBox(width: 12),
                ],

                // Save Draft (Step 4 only)
                if (_step == 3) ...[
                  Expanded(
                    child: GestureDetector(
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Draft saved!'), backgroundColor: _kGreen)),
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE4E2E0),
                          borderRadius: BorderRadius.circular(30)),
                        child: const Center(child: Text('Save Draft', style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700, color: _kText))))),
                  ),
                  const SizedBox(width: 12),
                ],

                // Next / Submit
                Expanded(
                  flex: 2,
                  child: GestureDetector(
                    onTap: nextDisabled || _uploading
                        ? null
                        : (_step == _totalSteps - 1 ? _handleSubmit : _next),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: nextDisabled ? null : const LinearGradient(
                          colors: [_kPrimary, _kPrimaryLt],
                          begin: Alignment.topLeft, end: Alignment.bottomRight),
                        color: nextDisabled ? const Color(0xFFBDBDBD) : null,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: nextDisabled ? null : [
                          BoxShadow(color: _kPrimary.withOpacity(0.3),
                            blurRadius: 16, offset: const Offset(0, 6))]),
                      child: Center(
                        child: _uploading
                            ? const SizedBox(width: 22, height: 22,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : Text(
                                _step == _totalSteps - 1 ? 'Submit Listing'
                                  : _step == 3 ? 'Continue to Step 5'
                                  : _step == 5 ? 'Next Step'
                                  : 'Next',
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white))),
                    ),
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── STEP 1: PROPERTY TYPE ────────────────────────────────────
class _Step1PropertyType extends ConsumerWidget {
  final VoidCallback onNext;
  const _Step1PropertyType({required this.onNext});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(postPropertyProvider);
    final notifier = ref.read(postPropertyProvider.notifier);

    final types = [
      {'label': 'Apartment', 'icon': Icons.apartment_rounded, 'desc': 'Flat, condo, studio, or loft in a shared building.'},
      {'label': 'House',     'icon': Icons.house_rounded,     'desc': 'Standalone home, villa, townhouse, or cottage.'},
      {'label': 'Studio',    'icon': Icons.single_bed_rounded,'desc': 'Compact open-plan living space.'},
      {'label': 'Villa',     'icon': Icons.villa_rounded,     'desc': 'Luxury standalone property with private grounds.'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('What kind of place\nare you listing?', style: TextStyle(
          fontSize: 28, fontWeight: FontWeight.w900, color: _kText, height: 1.2)),
        const SizedBox(height: 8),
        const Text('Choose the category that best describes your property.',
          style: TextStyle(fontSize: 14, color: _kTextSub, height: 1.5)),
        const SizedBox(height: 28),
        ...types.map((t) {
          final selected = state.propertyType == t['label'];
          return GestureDetector(
            onTap: () => notifier.setPropertyType(t['label'] as String),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _kSurface, borderRadius: BorderRadius.circular(20),
                border: Border.all(color: selected ? _kPrimary : _kBorder, width: selected ? 2 : 1),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 4))]),
              child: Row(children: [
                Container(width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: selected ? _kPrimary.withOpacity(0.1) : _kFieldBg,
                    borderRadius: BorderRadius.circular(14)),
                  child: Icon(t['icon'] as IconData, color: selected ? _kPrimary : _kMuted, size: 28)),
                const SizedBox(width: 16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t['label'] as String, style: TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w800,
                    color: selected ? _kPrimary : _kText)),
                  Text(t['desc'] as String, style: const TextStyle(fontSize: 12, color: _kMuted)),
                ])),
                if (selected) const Icon(Icons.check_circle_rounded, color: _kPrimary, size: 24),
              ]),
            ),
          );
        }),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: _kTeal.withOpacity(0.08), borderRadius: BorderRadius.circular(14)),
          child: const Row(children: [
            Icon(Icons.info_outline_rounded, color: _kTeal, size: 20),
            SizedBox(width: 12),
            Expanded(child: Text('You can change this later in your listing settings.',
              style: TextStyle(fontSize: 12, color: _kTextSub, height: 1.5))),
          ]),
        ),
      ],
    );
  }
}

// ─── STEP 2: LISTING TYPE ─────────────────────────────────────
class _Step2ListingType extends ConsumerWidget {
  const _Step2ListingType();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(postPropertyProvider);
    final notifier = ref.read(postPropertyProvider.notifier);
    final isRent = state.listingType == 'Rent';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("What's your intent?", style: TextStyle(
          fontSize: 28, fontWeight: FontWeight.w900, color: _kText)),
        const SizedBox(height: 8),
        const Text('Choose how you want to list your property.',
          style: TextStyle(fontSize: 14, color: _kTextSub, height: 1.5)),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: _kFieldBg, borderRadius: BorderRadius.circular(30)),
          child: Row(children: ['Rent', 'Sell'].map((type) {
            final active = state.listingType == type;
            return Expanded(child: GestureDetector(
              onTap: () => notifier.setListingType(type),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: active ? _kPrimary : Colors.transparent,
                  borderRadius: BorderRadius.circular(26)),
                child: Center(child: Text(type, style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w800,
                  color: active ? Colors.white : _kMuted))))));
          }).toList()),
        ),
        const SizedBox(height: 32),
        _InfoCard(
          icon: isRent ? Icons.key_rounded : Icons.sell_rounded,
          iconColor: isRent ? _kTeal : _kPrimary,
          title: isRent ? 'Passive Income' : 'Direct Sale',
          desc: isRent
              ? 'Perfect for owners looking for long-term tenants or short-term vacation rentals.'
              : 'Connect with serious buyers and manage your property sale at your own pace.',
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _kTeal.withOpacity(0.07), borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _kTeal.withOpacity(0.2))),
          child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.view_in_ar_rounded, color: _kTeal, size: 20),
            SizedBox(width: 12),
            Expanded(child: Text(
              'Paste a Kuula.co link to add a 3D virtual tour to your listing — free at kuula.co',
              style: TextStyle(fontSize: 12, color: _kTextSub, height: 1.6))),
          ]),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String desc;
  const _InfoCard({required this.icon, required this.iconColor, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _kSurface, borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 4))]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 44, height: 44,
          decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: iconColor, size: 22)),
        const SizedBox(height: 14),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: _kText)),
        const SizedBox(height: 6),
        Text(desc, style: const TextStyle(fontSize: 13, color: _kTextSub, height: 1.6)),
      ]),
    );
  }
}

// ─── STEP 3: PROPERTY DETAILS ─────────────────────────────────
class _Step3Details extends ConsumerStatefulWidget {
  const _Step3Details();
  @override
  ConsumerState<_Step3Details> createState() => _Step3DetailsState();
}

class _Step3DetailsState extends ConsumerState<_Step3Details> {
  late TextEditingController _areaCtrl;
  String _selectedCity = 'Select City';
  final _cities = ['Select City', 'Amman', 'Irbid', 'Zarqa', 'Aqaba', 'Jerash', 'Madaba', 'Salt'];

  @override
  void initState() {
    super.initState();
    final state = ref.read(postPropertyProvider);
    _areaCtrl = TextEditingController(text: state.area);
    _selectedCity = state.city.isEmpty ? 'Select City' : state.city;
  }

  @override
  void dispose() { _areaCtrl.dispose(); super.dispose(); }

  Future<void> _openMapPicker() async {
    final result = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(builder: (_) => _MapPickerScreen(
        initial: ref.read(postPropertyProvider).lat != null
            ? LatLng(ref.read(postPropertyProvider).lat!, ref.read(postPropertyProvider).lng!)
            : null)));
    if (result != null) {
      ref.read(postPropertyProvider.notifier).setLocation(result.latitude, result.longitude);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(postPropertyProvider);
    final notifier = ref.read(postPropertyProvider.notifier);
    final hasLocation = state.lat != null && state.lng != null;

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Property Details', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: _kText)),
      const SizedBox(height: 24),
      _CounterCard(title: 'Bedrooms', subtitle: 'Total sleeping areas', value: state.bedrooms,
        onDecrement: () { if (state.bedrooms > 0) notifier.setBedrooms(state.bedrooms - 1); },
        onIncrement: () => notifier.setBedrooms(state.bedrooms + 1)),
      const SizedBox(height: 12),
      _CounterCard(title: 'Bathrooms', subtitle: 'Washrooms & ensuites', value: state.bathrooms,
        onDecrement: () { if (state.bathrooms > 0) notifier.setBathrooms(state.bathrooms - 1); },
        onIncrement: () => notifier.setBathrooms(state.bathrooms + 1)),
      const SizedBox(height: 24),
      _FieldLabel('Total Area (M²)'),
      Container(
        decoration: BoxDecoration(color: _kFieldBg, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          Expanded(child: TextField(
            controller: _areaCtrl, keyboardType: TextInputType.number,
            style: const TextStyle(color: _kText, fontSize: 15), onChanged: notifier.setArea,
            decoration: const InputDecoration(hintText: 'e.g. 120', hintStyle: TextStyle(color: _kMuted),
              border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 16)))),
          const Padding(padding: EdgeInsets.only(right: 16),
            child: Text('SQ METERS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: _kPrimary, letterSpacing: 1))),
        ])),
      const SizedBox(height: 20),
      _FieldLabel('City'),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(color: _kFieldBg, borderRadius: BorderRadius.circular(16)),
        child: DropdownButtonHideUnderline(child: DropdownButton<String>(
          value: _selectedCity, isExpanded: true, dropdownColor: _kSurface,
          style: const TextStyle(color: _kText, fontSize: 15),
          icon: const Icon(Icons.keyboard_arrow_down, color: _kPrimary),
          items: _cities.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (v) {
            setState(() => _selectedCity = v!);
            if (v != 'Select City') notifier.setCity(v!);
          }))),
      const SizedBox(height: 20),
      _FieldLabel('Precise Location'),
      GestureDetector(
        onTap: _openMapPicker,
        child: Container(height: 180,
          decoration: BoxDecoration(color: _kFieldBg, borderRadius: BorderRadius.circular(20),
            border: Border.all(color: hasLocation ? _kPrimary : _kBorder.withOpacity(0.3), width: hasLocation ? 2 : 1)),
          child: hasLocation
              ? Stack(children: [
                  ClipRRect(borderRadius: BorderRadius.circular(19),
                    child: FlutterMap(
                      options: MapOptions(initialCenter: LatLng(state.lat!, state.lng!), initialZoom: 14,
                        interactionOptions: const InteractionOptions(flags: InteractiveFlag.none)),
                      children: [
                        TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.aqar.app'),
                        MarkerLayer(markers: [Marker(point: LatLng(state.lat!, state.lng!), width: 36, height: 36,
                          child: Container(decoration: const BoxDecoration(color: _kPrimary, shape: BoxShape.circle),
                            child: const Icon(Icons.home_rounded, color: Colors.white, size: 18)))]),
                      ])),
                  Positioned(bottom: 10, right: 10,
                    child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(color: _kPrimary, borderRadius: BorderRadius.circular(20)),
                      child: const Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.edit_location_alt_rounded, color: Colors.white, size: 14),
                        SizedBox(width: 6),
                        Text('Change', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))]))),
                  Positioned(top: 10, left: 10,
                    child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(10)),
                      child: Text('${state.lat!.toStringAsFixed(4)}, ${state.lng!.toStringAsFixed(4)}',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: _kPrimary)))),
                ])
              : Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    decoration: BoxDecoration(color: _kPrimary, borderRadius: BorderRadius.circular(30)),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.location_on_rounded, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Text('Choose on map', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14))])),
                  const SizedBox(height: 8),
                  const Text('Pin exact property coordinates', style: TextStyle(fontSize: 11, color: _kMuted))]))),
      )]

    );
  }
}

// ─── FULL-SCREEN MAP PICKER ───────────────────────────────────
class _MapPickerScreen extends StatefulWidget {
  final LatLng? initial;
  const _MapPickerScreen({this.initial});
  @override
  State<_MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<_MapPickerScreen> {
  static const _jordan = LatLng(31.9454, 35.9284);
  late LatLng _pinned;
  final MapController _mapCtrl = MapController();

  @override
  void initState() { super.initState(); _pinned = widget.initial ?? _jordan; }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: SafeArea(child: Stack(children: [
        FlutterMap(mapController: _mapCtrl,
          options: MapOptions(initialCenter: _pinned, initialZoom: 13,
            onTap: (_, latlng) => setState(() => _pinned = latlng)),
          children: [
            TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.aqar.app'),
            MarkerLayer(markers: [Marker(point: _pinned, width: 48, height: 48,
              child: Column(children: [
                Container(width: 36, height: 36,
                  decoration: const BoxDecoration(color: _kPrimary, shape: BoxShape.circle),
                  child: const Icon(Icons.home_rounded, color: Colors.white, size: 20)),
                CustomPaint(size: const Size(12, 8), painter: _TrianglePainter())]))]),
          ]),
        Positioned(top: 16, left: 16, right: 16,
          child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 12)]),
            child: Row(children: [
              GestureDetector(onTap: () => Navigator.pop(context),
                child: const Icon(Icons.arrow_back, color: _kPrimary, size: 22)),
              const SizedBox(width: 12),
              const Expanded(child: Text('Pin your property location',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _kText)))]))),
        Positioned(top: 90, left: 0, right: 0,
          child: Center(child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(20)),
            child: const Text('Tap anywhere on the map to pin location', style: TextStyle(color: Colors.white, fontSize: 12))))),
        Positioned(bottom: 24, left: 20, right: 20,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Text('📍 ${_pinned.latitude.toStringAsFixed(5)}, ${_pinned.longitude.toStringAsFixed(5)}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: _kPrimary))),
            const SizedBox(height: 12),
            GestureDetector(onTap: () => Navigator.pop(context, _pinned),
              child: Container(width: double.infinity, height: 54,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [_kPrimary, _kPrimaryLt], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [BoxShadow(color: _kPrimary.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6))]),
                child: const Center(child: Text('Confirm Location', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)))))
          ])),
      ])),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = _kPrimary;
    final path = Path()..moveTo(0, 0)..lineTo(size.width, 0)..lineTo(size.width / 2, size.height)..close();
    canvas.drawPath(path, paint);
  }
  @override
  bool shouldRepaint(_) => false;
}

// ─── SHARED WIDGETS ───────────────────────────────────────────
class _CounterCard extends StatelessWidget {
  final String title, subtitle;
  final int value;
  final VoidCallback onDecrement, onIncrement;
  const _CounterCard({required this.title, required this.subtitle,
    required this.value, required this.onDecrement, required this.onIncrement});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(color: _kSurface, borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))]),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _kText)),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: _kMuted))])),
        GestureDetector(onTap: onDecrement,
          child: Container(width: 38, height: 38, decoration: BoxDecoration(color: _kFieldBg, shape: BoxShape.circle),
            child: const Icon(Icons.remove_rounded, color: _kText, size: 18))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text('$value', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: _kText))),
        GestureDetector(onTap: onIncrement,
          child: Container(width: 38, height: 38, decoration: const BoxDecoration(color: _kPrimary, shape: BoxShape.circle),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 18))),
      ]));
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text.toUpperCase(), style: const TextStyle(
      fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: _kText)));
}

// ─── STEP 4: AMENITIES ────────────────────────────────────────
class _Step4Amenities extends ConsumerWidget {
  const _Step4Amenities();

  static const _amenityData = [
    {'key': 'WiFi',             'icon': Icons.wifi_rounded,          'desc': 'High-speed internet access'},
    {'key': 'Furnished',        'icon': Icons.chair_rounded,         'desc': 'Ready to move in with quality furniture'},
    {'key': 'Garden',           'icon': Icons.yard_rounded,          'desc': 'Private or shared outdoor green space'},
    {'key': 'Parking',          'icon': Icons.local_parking_rounded, 'desc': 'On-site secured parking space'},
    {'key': 'Balcony',          'icon': Icons.balcony_rounded,       'desc': 'Private terrace or balcony access'},
    {'key': 'Elevator',         'icon': Icons.elevator_rounded,      'desc': 'Building lift access to all floors'},
    {'key': 'Air Conditioning', 'icon': Icons.ac_unit_rounded,       'desc': 'Climate control system installed'},
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(postPropertyProvider);
    final notifier = ref.read(postPropertyProvider.notifier);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Core Amenities', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: _kText)),
      const SizedBox(height: 8),
      const Text('Select the features that describe your property.',
        style: TextStyle(fontSize: 14, color: _kTextSub, height: 1.5)),
      const SizedBox(height: 24),
      Container(
        decoration: BoxDecoration(color: _kSurface, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))]),
        child: Column(children: _amenityData.asMap().entries.map((e) {
          final i = e.key;
          final item = e.value;
          final key = item['key'] as String;
          final isOn = state.amenities[key] ?? false;
          return Column(children: [
            Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(children: [
                Container(width: 44, height: 44, decoration: BoxDecoration(color: _kFieldBg, borderRadius: BorderRadius.circular(10)),
                  child: Icon(item['icon'] as IconData, color: isOn ? _kPrimary : _kMuted, size: 22)),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(key, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _kText)),
                  Text(item['desc'] as String, style: const TextStyle(fontSize: 12, color: _kMuted))])),
                GestureDetector(onTap: () => notifier.toggleAmenity(key),
                  child: AnimatedContainer(duration: const Duration(milliseconds: 200),
                    width: 48, height: 26,
                    decoration: BoxDecoration(color: isOn ? _kPrimary : _kBorder.withOpacity(0.5), borderRadius: BorderRadius.circular(13)),
                    child: AnimatedAlign(duration: const Duration(milliseconds: 200),
                      alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(margin: const EdgeInsets.all(3), width: 20, height: 20,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle))))),
              ])),
            if (i < _amenityData.length - 1)
              const Divider(height: 1, color: Color(0xFFF0EDEB), indent: 20, endIndent: 20),
          ]);
        }).toList()),
      ),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: const Color(0xFFFFDBCF).withOpacity(0.4), borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Why these features matter?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _kText)),
          const SizedBox(height: 8),
          RichText(text: const TextSpan(
            style: TextStyle(fontSize: 13, color: _kTextSub, height: 1.6),
            children: [
              TextSpan(text: 'Listings with accurate amenities receive up to '),
              TextSpan(text: '45% more inquiries.', style: TextStyle(fontWeight: FontWeight.w800, color: _kPrimary)),
            ])),
        ])),
    ]);
  }
}

// ─── STEP 5: PRICING & TERMS ──────────────────────────────────
class _Step5Pricing extends ConsumerStatefulWidget {
  const _Step5Pricing();
  @override
  ConsumerState<_Step5Pricing> createState() => _Step5PricingState();
}

class _Step5PricingState extends ConsumerState<_Step5Pricing> {
  late TextEditingController _priceCtrl;

  @override
  void initState() {
    super.initState();
    _priceCtrl = TextEditingController(text: ref.read(postPropertyProvider).price);
  }

  @override
  void dispose() { _priceCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(postPropertyProvider);
    final notifier = ref.read(postPropertyProvider.notifier);
    final included = ['Water', 'Electricity', 'WiFi', 'Cleaning'];

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Set your price', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: _kText)),
      const SizedBox(height: 8),
      const Text('Position your property competitively within the Jordanian market.',
        style: TextStyle(fontSize: 14, color: _kTextSub, height: 1.5)),
      const SizedBox(height: 24),
      Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(color: _kFieldBg, borderRadius: BorderRadius.circular(16)),
        child: Row(children: ['Rent', 'Sell'].map((t) {
          final active = state.listingType == t;
          return Expanded(child: GestureDetector(onTap: () => notifier.setListingType(t),
            child: AnimatedContainer(duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(color: active ? _kSurface : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                boxShadow: active ? [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)] : null),
              child: Center(child: Text(t, style: TextStyle(fontWeight: FontWeight.w700, color: active ? _kPrimary : _kMuted))))));
        }).toList())),
      const SizedBox(height: 24),
      if (state.listingType == 'Rent') ...[
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Rental Frequency', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _kText)),
          Container(padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(color: _kFieldBg, borderRadius: BorderRadius.circular(20)),
            child: Row(children: ['Per Month', 'Per Night'].map((f) {
              final active = state.frequency == f;
              return GestureDetector(onTap: () => notifier.setFrequency(f),
                child: AnimatedContainer(duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(color: active ? _kPrimary : Colors.transparent, borderRadius: BorderRadius.circular(17)),
                  child: Text(f, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: active ? Colors.white : _kMuted))));
            }).toList())),
        ]),
        const SizedBox(height: 20),
      ],
      Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        decoration: BoxDecoration(color: _kSurface, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))]),
        child: Column(children: [
          Text(state.listingType == 'Rent' ? '${state.frequency.toUpperCase()} RATE' : 'SALE PRICE',
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: _kPrimary, letterSpacing: 1.5)),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic, children: [
            SizedBox(width: 160,
              child: TextField(controller: _priceCtrl, keyboardType: TextInputType.number,
                textAlign: TextAlign.center, onChanged: notifier.setPrice,
                style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w900, color: _kPrimary),
                decoration: const InputDecoration(hintText: '0',
                  hintStyle: TextStyle(color: Color(0xFFDBC1B7), fontSize: 52, fontWeight: FontWeight.w900),
                  border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero))),
            const Text(' JOD', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: _kPrimary)),
          ])])),
      const SizedBox(height: 24),
      if (state.listingType == 'Rent') ...[
        const Text('Minimum Stay', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _kText)),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: _kFieldBg, borderRadius: BorderRadius.circular(16)),
          child: Row(children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: _kSurface, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.calendar_today_rounded, color: _kTextSub, size: 18)),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Required Nights', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _kText)),
              Text('Optional constraint for short-term stays', style: TextStyle(fontSize: 11, color: _kMuted))])),
            GestureDetector(onTap: () { if (state.minStay > 1) notifier.setMinStay(state.minStay - 1); },
              child: Container(width: 30, height: 30, decoration: BoxDecoration(border: Border.all(color: _kBorder), shape: BoxShape.circle),
                child: const Icon(Icons.remove_rounded, size: 14, color: _kTextSub))),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('${state.minStay}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _kText))),
            GestureDetector(onTap: () => notifier.setMinStay(state.minStay + 1),
              child: Container(width: 30, height: 30, decoration: BoxDecoration(border: Border.all(color: _kBorder), shape: BoxShape.circle),
                child: const Icon(Icons.add_rounded, size: 14, color: _kPrimary))),
          ])),
        const SizedBox(height: 24),
        const Text('Included in Price', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _kText)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: included.map((item) {
          final active = state.included.contains(item);
          return GestureDetector(onTap: () => notifier.toggleIncluded(item),
            child: AnimatedContainer(duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(color: active ? _kTeal : _kFieldBg, borderRadius: BorderRadius.circular(20)),
              child: Text(item, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: active ? Colors.white : _kMuted))));
        }).toList()),
      ],
    ]);
  }
}

// ─── STEP 6: VISUAL GALLERY ───────────────────────────────────
class _Step6Gallery extends ConsumerWidget {
  const _Step6Gallery();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(postPropertyProvider);
    final notifier = ref.read(postPropertyProvider.notifier);
    final count = state.photos.length;
    final enough = count >= 5;

    Future<void> pickImages() async {
      final picker = ImagePicker();
      final picked = await picker.pickMultiImage(imageQuality: 85);
      if (picked.isNotEmpty) {
        final files = picked.map((x) => File(x.path)).toList();
        notifier.setPhotos([...state.photos, ...files]);
      }
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Visual Gallery', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: _kText)),
      const SizedBox(height: 8),
      const Text('Upload high-quality images. The first image will be the cover photo.',
        style: TextStyle(fontSize: 14, color: _kTextSub, height: 1.5)),
      const SizedBox(height: 24),
      GestureDetector(onTap: pickImages,
        child: Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 36),
          decoration: BoxDecoration(color: _kSurface, borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _kBorder, width: 1.5)),
          child: Column(children: [
            Container(width: 60, height: 60, decoration: BoxDecoration(color: _kPrimary.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.add_a_photo_rounded, color: _kPrimary, size: 28)),
            const SizedBox(height: 12),
            const Text('Add Photos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: _kText)),
            const Text('PNG, JPG or WEBP (Max. 10MB)', style: TextStyle(fontSize: 12, color: _kMuted))]))),
      const SizedBox(height: 20),
      if (state.photos.isNotEmpty) ...[
        GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10),
          itemCount: state.photos.length,
          itemBuilder: (context, i) => Stack(fit: StackFit.expand, children: [
            ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(state.photos[i], fit: BoxFit.cover)),
            if (i == 0) Positioned(top: 8, left: 8,
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: _kPrimary, borderRadius: BorderRadius.circular(20)),
                child: const Text('COVER', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1)))),
            Positioned(top: 8, right: 8, child: GestureDetector(
              onTap: () { final u = List<File>.from(state.photos)..removeAt(i); notifier.setPhotos(u); },
              child: Container(width: 28, height: 28, decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                child: const Icon(Icons.close_rounded, color: Colors.white, size: 16)))),
          ])),
        const SizedBox(height: 12),
      ],
      Text('$count/5 minimum required', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: enough ? _kGreen : _kRed)),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _kTeal.withOpacity(0.06), borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _kTeal.withOpacity(0.15))),
        child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.lightbulb_outline_rounded, color: _kTeal, size: 20),
          SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Photography Tips', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: _kTextSub)),
            SizedBox(height: 4),
            Text('Listings with 5+ high-quality photos get up to 3x more views.',
              style: TextStyle(fontSize: 12, color: _kMuted, height: 1.5))])),
        ])),
    ]);
  }
}

// ─── STEP 7: NEARBY POIS ─────────────────────────────────────
class _Step7NearbyPois extends ConsumerWidget {
  const _Step7NearbyPois();

  static const _pois = [
    {'key': 'mosque',       'emoji': '🕌', 'en': 'Mosque',       'ar': 'مسجد',    'icon': Icons.mosque_rounded},
    {'key': 'school',       'emoji': '🏫', 'en': 'School',       'ar': 'مدرسة',   'icon': Icons.school_rounded},
    {'key': 'pharmacy',     'emoji': '💊', 'en': 'Pharmacy',     'ar': 'صيدلية',  'icon': Icons.local_pharmacy_rounded},
    {'key': 'hospital',     'emoji': '🏥', 'en': 'Hospital',     'ar': 'مستشفى', 'icon': Icons.local_hospital_rounded},
    {'key': 'supermarket',  'emoji': '🛒', 'en': 'Supermarket',  'ar': 'سوبرماركت', 'icon': Icons.shopping_cart_rounded},
    {'key': 'bakery',       'emoji': '🥖', 'en': 'Bakery',       'ar': 'مخبز',    'icon': Icons.bakery_dining_rounded},
    {'key': 'park',         'emoji': '🌳', 'en': 'Park',         'ar': 'حديقة',   'icon': Icons.park_rounded},
    {'key': 'gym',          'emoji': '🏋️', 'en': 'Gym',          'ar': 'جيم',     'icon': Icons.fitness_center_rounded},
    {'key': 'clinic',       'emoji': '🩺', 'en': 'Clinic',       'ar': 'عيادة',   'icon': Icons.medical_services_rounded},
    {'key': 'restaurant',   'emoji': '🍽️', 'en': 'Restaurant',   'ar': 'مطعم',    'icon': Icons.restaurant_rounded},
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(postPropertyProvider);
    final notifier = ref.read(postPropertyProvider.notifier);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Nearby Places', style: TextStyle(
        fontSize: 28, fontWeight: FontWeight.w900, color: _kText)),
      const SizedBox(height: 8),
      const Text('Select amenities within ~500m of your property.',
        style: TextStyle(fontSize: 14, color: _kTextSub, height: 1.5)),
      const SizedBox(height: 6),
      Text('${state.nearbyPois.length} selected', style: TextStyle(
        fontSize: 12, fontWeight: FontWeight.w600,
        color: state.nearbyPois.isEmpty ? _kMuted : _kPrimary)),
      const SizedBox(height: 20),

      // ── POI list ─────────────────────────────────────────
      Container(
        decoration: BoxDecoration(color: _kSurface, borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))]),
        child: Column(children: _pois.asMap().entries.map((e) {
          final i = e.key;
          final poi = e.value;
          final key = poi['key'] as String;
          final isChecked = state.nearbyPois.contains(key);

          return Column(children: [
            GestureDetector(
              onTap: () => notifier.togglePoi(key),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                child: Row(children: [
                  // Icon stamp
                  Container(width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: isChecked ? _kPrimary.withOpacity(0.1) : _kFieldBg,
                      borderRadius: BorderRadius.circular(10)),
                    child: Icon(poi['icon'] as IconData,
                      color: isChecked ? _kPrimary : _kMuted, size: 22)),
                  const SizedBox(width: 14),

                  // Name + Arabic
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(poi['en'] as String, style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700,
                      color: isChecked ? _kPrimary : _kText)),
                    Text(poi['ar'] as String, style: const TextStyle(
                      fontSize: 12, color: _kMuted)),
                  ])),

                  // Emoji + Checkbox
                  Text(poi['emoji'] as String, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 24, height: 24,
                    decoration: BoxDecoration(
                      color: isChecked ? _kPrimary : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isChecked ? _kPrimary : _kBorder, width: 2)),
                    child: isChecked
                        ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                        : const SizedBox()),
                ])),
            ),
            if (i < _pois.length - 1)
              const Divider(height: 1, color: Color(0xFFF0EDEB), indent: 20, endIndent: 20),
          ]);
        }).toList()),
      ),
      const SizedBox(height: 20),

      // ── Info card ─────────────────────────────────────────
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _kTeal.withOpacity(0.07), borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _kTeal.withOpacity(0.2))),
        child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.info_outline_rounded, color: _kTeal, size: 20),
          SizedBox(width: 12),
          Expanded(child: Text(
            'Buyers and renters actively filter by nearby amenities. Properties near mosques, schools and supermarkets get significantly more inquiries.',
            style: TextStyle(fontSize: 12, color: _kTextSub, height: 1.5))),
        ]),
      ),
    ]);
  }
}

// ─── STEP 8: REVIEW & SUBMIT ──────────────────────────────────
class _Step8Review extends ConsumerWidget {
  final VoidCallback onSubmit;
  const _Step8Review({required this.onSubmit});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(postPropertyProvider);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Review & Submit', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: _kText)),
      const SizedBox(height: 8),
      const Text('Review your listing before publishing.',
        style: TextStyle(fontSize: 14, color: _kTextSub, height: 1.5)),
      const SizedBox(height: 24),
      _ReviewRow('Property Type', s.propertyType),
      _ReviewRow('Listing Type', s.listingType),
      _ReviewRow('Bedrooms', '${s.bedrooms}'),
      _ReviewRow('Bathrooms', '${s.bathrooms}'),
      _ReviewRow('Area', s.area.isEmpty ? '—' : '${s.area} m²'),
      _ReviewRow('City', s.city.isEmpty ? '—' : s.city),
      _ReviewRow('Location', s.lat != null ? '${s.lat!.toStringAsFixed(4)}, ${s.lng!.toStringAsFixed(4)}' : '—'),
      _ReviewRow('Price', s.price.isEmpty ? '—' : '${s.price} JOD'),
      _ReviewRow('Frequency', s.frequency),
      _ReviewRow('Min Stay', '${s.minStay} night(s)'),
      _ReviewRow('Amenities', s.amenities.entries.where((e) => e.value).map((e) => e.key).join(', ').isEmpty
          ? 'None' : s.amenities.entries.where((e) => e.value).map((e) => e.key).join(', ')),
      _ReviewRow('Nearby Places', s.nearbyPois.isEmpty ? 'None selected' : s.nearbyPois.join(', ')),
      _ReviewRow('Photos', '${s.photos.length} uploaded'),
      const SizedBox(height: 24),
      Container(padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: _kPrimary.withOpacity(0.06), borderRadius: BorderRadius.circular(14)),
        child: const Row(children: [
          Icon(Icons.check_circle_outline_rounded, color: _kPrimary, size: 20),
          SizedBox(width: 12),
          Expanded(child: Text(
            'Your listing will be reviewed by our team within 24 hours before going live.',
            style: TextStyle(fontSize: 12, color: _kTextSub, height: 1.5))),
        ])),
    ]);
  }
}

class _ReviewRow extends StatelessWidget {
  final String label, value;
  const _ReviewRow(this.label, this.value);
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(color: _kSurface, borderRadius: BorderRadius.circular(4)),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(fontSize: 13, color: _kMuted)),
        Flexible(child: Text(value, textAlign: TextAlign.right,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: _kText))),
      ]));
  }
}

class _SuccessScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 80, height: 80,
            decoration: BoxDecoration(color: const Color(0xFF4CAF7D).withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.check_circle_rounded, color: Color(0xFF4CAF7D), size: 48)),
          const SizedBox(height: 24),
          const Text('Under Review', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: _kText)),
          const SizedBox(height: 12),
          const Text('Your listing has been submitted and is pending review. We\'ll notify you once it goes live.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: _kTextSub, height: 1.6)),
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(color: const Color(0xFFFFDBCF).withOpacity(0.5), borderRadius: BorderRadius.circular(20)),
            child: const Text('Status: PENDING', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: _kPrimary))),
        ])));
  }
}
