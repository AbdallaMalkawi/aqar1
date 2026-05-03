import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:go_router/go_router.dart';
import 'package:dio/dio.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/api_service.dart';
import '../widgets/property_card.dart';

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

// ─── MAP PROPERTY MODEL ───────────────────────────────────────
class MapProperty {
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
  final double lat;
  final double lng;
  bool isFavorite;

  MapProperty({
    required this.id, required this.title, required this.location,
    required this.beds, required this.baths, required this.price,
    required this.priceUnit, required this.badge, required this.badgeColor,
    required this.imageUrl, required this.lat, required this.lng,
    this.isFavorite = false,
  });

  PropertyModel toPropertyModel() => PropertyModel(
    id: id, title: title, location: location,
    beds: beds, baths: baths, price: price, priceUnit: priceUnit,
    badge: badge, badgeColor: badgeColor, imageUrl: imageUrl,
    isFavorite: isFavorite,
  );

  factory MapProperty.fromJson(Map<String, dynamic> json) {
    return MapProperty(
      id: json['id'].toString(),
      title: json['title'] ?? '',
      location: json['location'] ?? '',
      beds: json['beds']?.toString() ?? '0',
      baths: json['baths']?.toString() ?? '0',
      price: json['price']?.toString() ?? '0 JOD',
      priceUnit: json['priceUnit'] ?? '/mo',
      badge: json['badge'] ?? 'Listed',
      badgeColor: const Color(0xFF4CAF7D),
      imageUrl: json['imageUrl'] ?? '',
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      isFavorite: json['isFavorite'] ?? false,
    );
  }
}

// ─── DUMMY FALLBACK DATA ──────────────────────────────────────
final List<MapProperty> _dummyProperties = [
  MapProperty(id: '1', title: 'Al-Husun Contemporary Loft', location: 'Al-Husun, Irbid',
    beds: '3', baths: '2', price: '450 JOD', priceUnit: '/mo',
    badge: 'Verified', badgeColor: const Color(0xFF4CAF7D),
    imageUrl: 'https://images.unsplash.com/photo-1631679706909-1844bbd07221?w=600&q=80',
    lat: 32.5556, lng: 35.8500, isFavorite: true),
  MapProperty(id: '2', title: 'University District Studio', location: 'Irbid City',
    beds: '1', baths: '1', price: '180 JOD', priceUnit: '/mo',
    badge: 'Verified', badgeColor: const Color(0xFF4CAF7D),
    imageUrl: 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=600&q=80',
    lat: 32.5500, lng: 35.8550),
  MapProperty(id: '3', title: 'Abdoun Heights Penthouse', location: 'Abdoun, Amman',
    beds: '4', baths: '3', price: '1,200 JOD', priceUnit: '',
    badge: 'Expert Agent', badgeColor: const Color(0xFF4CAF7D),
    imageUrl: 'https://images.unsplash.com/photo-1613490493576-7fde63acd811?w=600&q=80',
    lat: 31.9700, lng: 35.8700, isFavorite: true),
  MapProperty(id: '4', title: 'Jabal Amman Retreat', location: 'Jabal Amman',
    beds: '2', baths: '2', price: '650 JOD', priceUnit: '/mo',
    badge: 'Verified', badgeColor: const Color(0xFF4CAF7D),
    imageUrl: 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=600&q=80',
    lat: 31.9550, lng: 35.9200),
  MapProperty(id: '5', title: 'Sweifieh Luxury Suite', location: 'Sweifieh, Amman',
    beds: '3', baths: '2', price: '900 JOD', priceUnit: '/mo',
    badge: 'Premium', badgeColor: const Color(0xFFD4843A),
    imageUrl: 'https://images.unsplash.com/photo-1484154218962-a197022b5858?w=600&q=80',
    lat: 31.9600, lng: 35.8800),
];

// ─── FILTER STATE ─────────────────────────────────────────────
class FilterState {
  String propertyType;
  int? minBeds;
  RangeValues priceRange;

  FilterState({
    this.propertyType = 'Any',
    this.minBeds,
    this.priceRange = const RangeValues(0, 2000),
  });

  FilterState copyWith({String? propertyType, int? minBeds, RangeValues? priceRange}) {
    return FilterState(
      propertyType: propertyType ?? this.propertyType,
      minBeds: minBeds ?? this.minBeds,
      priceRange: priceRange ?? this.priceRange,
    );
  }
}

// ─── MAP SCREEN ───────────────────────────────────────────────
class MapScreen extends StatefulWidget {
  final String? city;
  const MapScreen({super.key, this.city});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchCtrl = TextEditingController();

  // ── Voice search ────────────────────────────────────────────
  final SpeechToText _speech = SpeechToText();
  bool _isRecording = false;
  bool _speechReady = false;

  String _activeFilter = 'All';
  final List<String> _cityFilters = ['All', 'Irbid', 'Amman', 'Zarqa', 'Aqaba'];

  List<MapProperty> _properties = [];
  bool _loading = true;
  bool _searching = false;
  MapProperty? _selectedProperty;
  FilterState _filters = FilterState();

  static const LatLng _jordanCenter = LatLng(31.9454, 35.9284);

  @override
  void initState() {
    super.initState();
    _activeFilter = widget.city ?? 'All';
    if (widget.city != null) _searchCtrl.text = widget.city!;
    _fetchProperties();
    _initSpeech();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _speech.stop();
    super.dispose();
  }

  // ─── INIT SPEECH ────────────────────────────────────────────
  Future<void> _initSpeech() async {
    final ready = await _speech.initialize();
    if (mounted) setState(() => _speechReady = ready);
  }

  // ─── REQUEST MIC PERMISSION + START RECORDING ───────────────
  Future<void> _startVoiceSearch() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Microphone permission is required for voice search.'),
            backgroundColor: Color(0xFFB00020),
          ),
        );
      }
      return;
    }

    if (!_speechReady) {
      await _initSpeech();
      if (!_speechReady) return;
    }

    setState(() => _isRecording = true);

    await _speech.listen(
      onResult: (result) {
        if (result.finalResult) {
          final text = result.recognizedWords;
          _searchCtrl.text = text;
          setState(() => _isRecording = false);
          _sendVoiceToApi(text);
        }
      },
      listenFor: const Duration(seconds: 10),
      pauseFor: const Duration(seconds: 3),
      localeId: 'en_US',
    );
  }

  // ─── STOP RECORDING ─────────────────────────────────────────
  Future<void> _stopVoiceSearch() async {
    await _speech.stop();
    if (mounted) setState(() => _isRecording = false);
  }

  // ─── SEND VOICE RESULT TO POST /api/search/voice ─────────────
  Future<void> _sendVoiceToApi(String transcript) async {
    if (transcript.trim().isEmpty) return;
    setState(() => _searching = true);

    try {
      final response = await apiService.dio.post(
        '/search/voice',
        data: {'transcript': transcript.trim()},
      );
      final list = (response.data as List).map((j) => MapProperty.fromJson(j)).toList();
      if (mounted) {
        setState(() { _properties = list; _searching = false; _selectedProperty = null; });
        if (list.isNotEmpty) {
          _mapController.move(LatLng(list.first.lat, list.first.lng), 12);
        }
      }
    } catch (_) {
      // Fallback: use transcript as text search
      if (mounted) _search(transcript);
    }
  }

  // ─── FETCH MAP PROPERTIES ───────────────────────────────────
  Future<void> _fetchProperties() async {
    setState(() => _loading = true);
    try {
      final response = await apiService.dio.get('/properties/map');
      final list = (response.data as List).map((j) => MapProperty.fromJson(j)).toList();
      setState(() { _properties = list; _loading = false; });
    } catch (_) {
      setState(() { _properties = _dummyProperties; _loading = false; });
    }
  }

  // ─── TEXT SEARCH ────────────────────────────────────────────
  Future<void> _search(String query) async {
    if (query.trim().isEmpty) { _fetchProperties(); return; }
    setState(() => _searching = true);
    try {
      final response = await apiService.dio.get(
        '/search/filter',
        queryParameters: {'q': query.trim()},
      );
      final list = (response.data as List).map((j) => MapProperty.fromJson(j)).toList();
      setState(() { _properties = list; _searching = false; _selectedProperty = null; });
      if (list.isNotEmpty) _mapController.move(LatLng(list.first.lat, list.first.lng), 12);
    } catch (_) {
      final q = query.toLowerCase();
      final filtered = _dummyProperties.where((p) =>
        p.title.toLowerCase().contains(q) || p.location.toLowerCase().contains(q)).toList();
      setState(() { _properties = filtered.isEmpty ? _dummyProperties : filtered; _searching = false; });
    }
  }

  List<MapProperty> get _filtered {
    if (_activeFilter == 'All') return _properties;
    return _properties.where((p) =>
      p.location.toLowerCase().contains(_activeFilter.toLowerCase())).toList();
  }

  void _applyFilter(String filter) {
    setState(() { _activeFilter = filter; _selectedProperty = null; });
    final filtered = _filtered;
    if (filtered.isNotEmpty) {
      _mapController.move(LatLng(filtered.first.lat, filtered.first.lng), 12);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Map ───────────────────────────────────────────
            _loading
                ? const Center(child: CircularProgressIndicator(color: _kDarkRed))
                : FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _jordanCenter,
                      initialZoom: 8,
                      onTap: (_, __) => setState(() => _selectedProperty = null),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.aqar.app',
                      ),
                      MarkerLayer(
                        markers: _filtered.map((p) => Marker(
                          point: LatLng(p.lat, p.lng),
                          width: 90, height: 36,
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedProperty = p),
                            child: _PriceMarker(price: p.price, selected: _selectedProperty?.id == p.id),
                          ),
                        )).toList(),
                      ),
                    ],
                  ),

            // ── Search bar ────────────────────────────────────
            Positioned(
              top: 16, left: 16, right: 16,
              child: _MapSearchBar(
                controller: _searchCtrl,
                searching: _searching,
                isRecording: _isRecording,
                onSubmitted: _search,
                onFilterTap: () => context.push('/filters'),
                onBack: () => context.pop(),
                onMicTap: _isRecording ? _stopVoiceSearch : _startVoiceSearch,
              ),
            ),

            // ── City filter chips ─────────────────────────────
            Positioned(
              top: 80, left: 0, right: 0,
              child: SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _cityFilters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final f = _cityFilters[i];
                    final active = f == _activeFilter;
                    return GestureDetector(
                      onTap: () => _applyFilter(f),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: active ? _kDarkRed : _kSurface.withOpacity(0.95),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: active ? _kDarkRed : _kFieldBd),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 6)],
                        ),
                        child: Text(f, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                          color: active ? Colors.white : _kMuted)),
                      ),
                    );
                  },
                ),
              ),
            ),

            // ── Recording ripple overlay ──────────────────────
            if (_isRecording)
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: false,
                  child: GestureDetector(
                    onTap: _stopVoiceSearch,
                    child: Container(
                      color: Colors.black.withOpacity(0.4),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _RippleMic(),
                            const SizedBox(height: 24),
                            const Text('Listening...', style: TextStyle(
                              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            const Text('Tap anywhere to stop', style: TextStyle(
                              color: Colors.white54, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // ── Property card on marker tap ───────────────────
            // ── Empty search state ────────────────────────────────────
            if (_filtered.isEmpty && !_loading && !_isRecording)
              Positioned(
                bottom: 24, left: 16, right: 16,
                child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: _kSurface, borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _kFieldBd)),
                    child: Row(children: [
                      const Icon(Icons.search_off_rounded, color: _kMuted, size: 28),
                      const SizedBox(width: 14),
                      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('No properties found', style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700, color: _kText)),
                        Text('Try a different city or search term.',
                            style: TextStyle(fontSize: 12, color: _kTextSub)),
                      ])),
                    ])),
              ),
            if (_selectedProperty != null && !_isRecording)
              Positioned(
                bottom: 24, left: 16, right: 16,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedProperty = null),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color: _kSurface, shape: BoxShape.circle,
                            border: Border.all(color: _kFieldBd),
                          ),
                          child: const Icon(Icons.close, color: _kText, size: 16),
                        ),
                      ),
                    ),
                    PropertyCard(
                      property: _selectedProperty!.toPropertyModel(),
                      width: double.infinity,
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

// ─── RIPPLE MIC ANIMATION ─────────────────────────────────────
class _RippleMic extends StatefulWidget {
  @override
  State<_RippleMic> createState() => _RippleMicState();
}

class _RippleMicState extends State<_RippleMic> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
    _scale   = Tween<double>(begin: 1.0, end: 2.2).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _opacity = Tween<double>(begin: 0.6, end: 0.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100, height: 100,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Ripple ring
          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => Transform.scale(
              scale: _scale.value,
              child: Opacity(
                opacity: _opacity.value,
                child: Container(
                  width: 70, height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _kDarkRed, width: 2),
                  ),
                ),
              ),
            ),
          ),
          // Mic button
          Container(
            width: 70, height: 70,
            decoration: const BoxDecoration(
              color: _kDarkRed, shape: BoxShape.circle,
            ),
            child: const Icon(Icons.mic_rounded, color: Colors.white, size: 32),
          ),
        ],
      ),
    );
  }
}

// ─── PRICE MARKER ─────────────────────────────────────────────
class _PriceMarker extends StatelessWidget {
  final String price;
  final bool selected;
  const _PriceMarker({required this.price, required this.selected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? _kDarkRed : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(selected ? 0.4 : 0.2),
            blurRadius: selected ? 12 : 6, offset: const Offset(0, 3)),
        ],
        border: Border.all(color: selected ? _kDarkRed : Colors.white, width: 1.5),
      ),
      child: Text(price, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800,
        color: selected ? Colors.white : const Color(0xFF0F0F0F))),
    );
  }
}

// ─── MAP SEARCH BAR ───────────────────────────────────────────
class _MapSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final bool searching;
  final bool isRecording;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onFilterTap;
  final VoidCallback onBack;
  final VoidCallback onMicTap;

  const _MapSearchBar({
    required this.controller, required this.searching,
    required this.isRecording, required this.onSubmitted,
    required this.onFilterTap, required this.onBack, required this.onMicTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isRecording ? _kDarkRed : _kFieldBd, width: isRecording ? 1.5 : 1),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Row(
        children: [
          GestureDetector(onTap: onBack, child: const Icon(Icons.arrow_back, color: _kText, size: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              style: const TextStyle(color: _kText, fontSize: 14),
              textInputAction: TextInputAction.search,
              onSubmitted: onSubmitted,
              decoration: const InputDecoration(
                hintText: 'Search city or area...',
                hintStyle: TextStyle(color: _kMuted, fontSize: 14),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          // ── Mic button (tap to start/stop recording) ────────
          searching
              ? const SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(color: _kDarkRed, strokeWidth: 2))
              : GestureDetector(
                  onTap: onMicTap,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: isRecording ? _kDarkRed.withOpacity(0.2) : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isRecording ? Icons.mic_rounded : Icons.mic_none_rounded,
                      color: _kDarkRed, size: 22,
                    ),
                  ),
                ),
          const SizedBox(width: 10),
          // Filter icon
          GestureDetector(
            onTap: onFilterTap,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _kDarkRed.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.tune_rounded, color: _kDarkRed, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── FILTERS BOTTOM SHEET ─────────────────────────────────────
class _FiltersSheet extends StatefulWidget {
  final FilterState initial;
  final ValueChanged<FilterState> onApply;
  final VoidCallback onReset;
  const _FiltersSheet({required this.initial, required this.onApply, required this.onReset});

  @override
  State<_FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<_FiltersSheet> {
  late FilterState _f;
  final List<String> _types    = ['Any', 'Apartment', 'Villa', 'Studio', 'Office'];
  final List<int?>   _bedsList = [null, 1, 2, 3, 4];

  @override
  void initState() { super.initState(); _f = widget.initial; }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Filters', style: TextStyle(color: _kText, fontSize: 20, fontWeight: FontWeight.w700)),
                  TextButton(onPressed: widget.onReset,
                    child: const Text('Reset all', style: TextStyle(color: _kDarkRed, fontWeight: FontWeight.w600))),
                ],
              ),
              const SizedBox(height: 20),
              const Text('Property Type', style: TextStyle(color: _kTextSub, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8, runSpacing: 8,
                children: _types.map((t) {
                  final active = t == _f.propertyType;
                  return GestureDetector(
                    onTap: () => setState(() => _f = _f.copyWith(propertyType: t)),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? _kDarkRed : _kFieldBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: active ? _kDarkRed : _kFieldBd),
                      ),
                      child: Text(t, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600,
                        color: active ? Colors.white : _kTextSub)),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              const Text('Min. Bedrooms', style: TextStyle(color: _kTextSub, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
              const SizedBox(height: 10),
              Row(
                children: _bedsList.map((b) {
                  final active = b == _f.minBeds;
                  final label = b == null ? 'Any' : '$b+';
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _f = _f.copyWith(minBeds: b)),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: active ? _kDarkRed : _kFieldBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: active ? _kDarkRed : _kFieldBd),
                        ),
                        child: Center(child: Text(label, style: TextStyle(fontSize: 13,
                          fontWeight: FontWeight.w700, color: active ? Colors.white : _kTextSub))),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Price Range (JOD)', style: TextStyle(color: _kTextSub, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
                  Text('${_f.priceRange.start.toInt()} – ${_f.priceRange.end.toInt()} JOD',
                    style: const TextStyle(color: _kAmber, fontSize: 12, fontWeight: FontWeight.w700)),
                ],
              ),
              SliderTheme(
                data: SliderThemeData(
                  activeTrackColor: _kDarkRed, inactiveTrackColor: _kFieldBd,
                  thumbColor: _kDarkRed, overlayColor: _kDarkRed.withOpacity(0.1),
                  rangeThumbShape: const RoundRangeSliderThumbShape(enabledThumbRadius: 8),
                ),
                child: RangeSlider(
                  values: _f.priceRange, min: 0, max: 2000, divisions: 40,
                  onChanged: (v) => setState(() => _f = _f.copyWith(priceRange: v)),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => widget.onApply(_f),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kDarkRed, padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Apply Filters', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
