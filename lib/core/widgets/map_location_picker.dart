import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/location_service.dart';
import '../services/places_service.dart';
import '../theme/app_colors.dart';
import 'savorar_text_field.dart';

class LocationPickResult {
  const LocationPickResult({
    required this.lat,
    required this.lng,
    required this.address,
    required this.city,
    required this.state,
    required this.zip,
    required this.label,
  });
  final double lat;
  final double lng;
  final String address;
  final String city;
  final String state;
  final String zip;
  final String label;
}

class MapLocationPicker extends StatefulWidget {
  const MapLocationPicker({super.key});

  static Future<LocationPickResult?> show(BuildContext context) =>
      Navigator.of(context).push<LocationPickResult?>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => const MapLocationPicker(),
        ),
      );

  @override
  State<MapLocationPicker> createState() => _MapLocationPickerState();
}

class _MapLocationPickerState extends State<MapLocationPicker> {
  // Default: New York
  LatLng _center = const LatLng(40.7128, -74.0060);
  PlaceDetails? _details;
  bool _geocoding = false;

  GoogleMapController? _mapController;
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  final _labelCtrl = TextEditingController();

  List<PlaceSuggestion> _suggestions = [];
  bool _searching = false;
  String? _suggestError; // null when fine, message when something blocks results
  bool _suggestNoKey = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _tryMyLocation();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    _labelCtrl.dispose();
    super.dispose();
  }

  Future<void> _tryMyLocation() async {
    final status = await Permission.location.request();
    if (!status.isGranted || !mounted) return;
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      if (!mounted) return;
      final target = LatLng(pos.latitude, pos.longitude);
      setState(() => _center = target);
      _mapController?.animateCamera(CameraUpdate.newLatLngZoom(target, 15));
      _reverseGeocode(target);
    } catch (_) {}
  }

  Future<void> _reverseGeocode(LatLng pos) async {
    setState(() {
      _geocoding = true;
      _details = null;
    });
    final result = await GetIt.instance<LocationService>()
        .reverseGeocode(pos.latitude, pos.longitude);
    if (mounted) {
      setState(() {
        _details = result;
        _geocoding = false;
      });
    }
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    if (value.trim().length < 2) {
      setState(() {
        _suggestions = [];
        _suggestError = null;
        _suggestNoKey = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 350),
        () => _fetchSuggestions(value.trim()));
  }

  Future<void> _fetchSuggestions(String input) async {
    setState(() {
      _searching = true;
      _suggestError = null;
    });
    final result = await GetIt.instance<PlacesService>().autocomplete(input);
    if (!mounted) return;
    setState(() {
      _searching = false;
      switch (result) {
        case AutocompleteOk(:final suggestions):
          _suggestions = suggestions;
          _suggestError = null;
          _suggestNoKey = false;
        case AutocompleteNoKey():
          _suggestions = [];
          _suggestNoKey = true;
          _suggestError = null;
        case AutocompleteError(:final message):
          _suggestions = [];
          _suggestError = message;
          _suggestNoKey = false;
      }
    });
  }

  Future<void> _selectSuggestion(PlaceSuggestion s) async {
    _searchFocus.unfocus();
    setState(() {
      _suggestions = [];
      _searchCtrl.text = s.mainText;
    });
    final details = await GetIt.instance<PlacesService>().getPlaceDetails(s.placeId);
    if (!mounted || details == null) return;
    if (details.lat != null && details.lng != null) {
      final target = LatLng(details.lat!, details.lng!);
      setState(() {
        _center = target;
        _details = details;
      });
      _mapController?.animateCamera(CameraUpdate.newLatLngZoom(target, 15));
    }
  }

  void _onCameraIdle() => _reverseGeocode(_center);

  void _confirm() {
    if (_details == null) return;
    _showLabelSheet();
  }

  void _showLabelSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final inset = MediaQuery.of(ctx).viewInsets.bottom;
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + inset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.text3.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Name this address',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _details!.address.isNotEmpty
                    ? '${_details!.address}, ${_details!.city}'
                    : _details!.city,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.text3),
              ),
              const SizedBox(height: 16),
              _LabelTextField(controller: _labelCtrl),
              const SizedBox(height: 16),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  onPressed: () {
                    final label = _labelCtrl.text.trim();
                    if (label.isEmpty) return;
                    Navigator.pop(ctx);
                    Navigator.of(context).pop(LocationPickResult(
                      lat: _details!.lat ?? _center.latitude,
                      lng: _details!.lng ?? _center.longitude,
                      address: _details!.address,
                      city: _details!.city,
                      state: _details!.state,
                      zip: _details!.zip,
                      label: label,
                    ));
                  },
                  child: const Text(
                    'Save address',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.text),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Pick location',
          style: TextStyle(
            color: AppColors.text,
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
      ),
      body: Stack(
        children: [
          // Map
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _center, zoom: 14),
            onMapCreated: (c) => _mapController = c,
            onCameraMove: (pos) => _center = pos.target,
            onCameraIdle: _onCameraIdle,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),

          // Crosshair
          const Center(
            child: Icon(
              Icons.add,
              size: 44,
              color: AppColors.primary,
              shadows: [Shadow(color: Colors.black38, blurRadius: 4)],
            ),
          ),

          // Search bar + suggestions
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SearchBar(
                  controller: _searchCtrl,
                  focusNode: _searchFocus,
                  searching: _searching,
                  onChanged: _onSearchChanged,
                  onClear: () {
                    _searchCtrl.clear();
                    setState(() {
                      _suggestions = [];
                      _suggestError = null;
                      _suggestNoKey = false;
                    });
                  },
                ),
                if (_suggestions.isNotEmpty)
                  _SuggestionsList(
                    suggestions: _suggestions,
                    onSelect: _selectSuggestion,
                  )
                else if (_suggestNoKey)
                  const _SuggestNote(
                    icon: Icons.info_outline,
                    title: 'Location search unavailable',
                    body:
                        'Move the map to pick a location, or rebuild the app with SAVORAR_MAPS_API_KEY configured.',
                  )
                else if (_suggestError != null)
                  _SuggestNote(
                    icon: Icons.wifi_off,
                    title: "Couldn't load suggestions",
                    body: 'Tap to retry — $_suggestError',
                    onTap: () => _fetchSuggestions(_searchCtrl.text.trim()),
                  )
                else if (_searchCtrl.text.trim().length >= 2 && !_searching)
                  const _SuggestNote(
                    icon: Icons.search_off,
                    title: 'No matches',
                    body: 'Try a different street, city, or landmark.',
                  ),
              ],
            ),
          ),

          // My location FAB
          Positioned(
            right: 12,
            bottom: 110,
            child: FloatingActionButton.small(
              backgroundColor: AppColors.surface,
              onPressed: _tryMyLocation,
              child: const Icon(Icons.my_location, color: AppColors.primary),
            ),
          ),

          // Address bar + confirm
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                16,
                14,
                16,
                14 + MediaQuery.of(context).padding.bottom,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _geocoding
                            ? const Text('Locating…',
                                style: TextStyle(
                                    fontSize: 13, color: AppColors.text3))
                            : Text(
                                _details != null
                                    ? _details!.address.isNotEmpty
                                        ? '${_details!.address}, ${_details!.city}, ${_details!.state} ${_details!.zip}'
                                        : '${_details!.city}, ${_details!.state}'
                                    : 'Move map to pick location',
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.text,
                                    fontWeight: FontWeight.w500),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _details != null
                            ? AppColors.primary
                            : AppColors.surface2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      onPressed: _details != null ? _confirm : null,
                      child: Text(
                        'Confirm location',
                        style: TextStyle(
                          color: _details != null
                              ? Colors.white
                              : AppColors.text3,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.searching,
    required this.onChanged,
    required this.onClear,
  });
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool searching;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final suffix = searching
        ? const Padding(
            padding: EdgeInsets.all(14),
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        : (controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close, size: 18),
                color: AppColors.text3,
                onPressed: onClear,
                splashRadius: 20,
              )
            : null);
    return Material(
      elevation: 6,
      borderRadius: BorderRadius.circular(14),
      shadowColor: Colors.black54,
      child: SavorarTextField(
        controller: controller,
        focusNode: focusNode,
        hintText: 'Search for a location…',
        prefixIcon: Icons.search,
        suffix: suffix,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
      ),
    );
  }
}

class _SuggestionsList extends StatelessWidget {
  const _SuggestionsList({
    required this.suggestions,
    required this.onSelect,
  });
  final List<PlaceSuggestion> suggestions;
  final ValueChanged<PlaceSuggestion> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 260),
      margin: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.hairline),
        boxShadow: const [
          BoxShadow(color: Colors.black54, blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: ListView.separated(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        itemCount: suggestions.length,
        separatorBuilder: (_, __) =>
            const Divider(height: 1, color: AppColors.hairline),
        itemBuilder: (_, i) {
          final s = suggestions[i];
          return InkWell(
            onTap: () => onSelect(s),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 18, color: AppColors.text3),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.mainText,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (s.secondaryText.isNotEmpty)
                          Text(
                            s.secondaryText,
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.text3),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LabelTextField extends StatelessWidget {
  const _LabelTextField({required this.controller});
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return SavorarTextField(
      controller: controller,
      hintText: 'e.g. Home, Work, Gym…',
      prefixIcon: Icons.label_outline,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
    );
  }
}

class _SuggestNote extends StatelessWidget {
  const _SuggestNote({
    required this.icon,
    required this.title,
    required this.body,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 18, color: AppColors.text3),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        body,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.text3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
