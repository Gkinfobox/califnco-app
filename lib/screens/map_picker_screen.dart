import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});
  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final _map = MapController();
  final _search = TextEditingController();
  LatLng _pin = const LatLng(12.9675, 80.1491); // Pallavaram, Chennai
  String _address = 'Tap the map to drop a pin';
  bool _busy = false;
  static const _headers = {'User-Agent': 'califnco-app/1.0'};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _snack(String t) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));
  }

  Future<void> _reverse(LatLng p) async {
    setState(() {
      _pin = p;
      _busy = true;
    });
    try {
      final r = await http.get(
          Uri.parse(
              'https://nominatim.openstreetmap.org/reverse?format=json&lat=${p.latitude}&lon=${p.longitude}'),
          headers: _headers);
      final d = jsonDecode(r.body);
      _address = d['display_name'] ??
          '${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}';
    } catch (_) {
      _address =
      '${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}';
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _find() async {
    final q = _search.text.trim();
    if (q.isEmpty) return;
    try {
      final r = await http.get(
          Uri.parse(
              'https://nominatim.openstreetmap.org/search?format=json&limit=1&q=${Uri.encodeComponent(q)}'),
          headers: _headers);
      final list = jsonDecode(r.body) as List;
      if (list.isEmpty) {
        _snack('Place not found');
        return;
      }
      final p =
      LatLng(double.parse(list[0]['lat']), double.parse(list[0]['lon']));
      _map.move(p, 16);
      await _reverse(p);
    } catch (_) {
      _snack('Search failed. Check your internet connection.');
    }
  }

  Future<void> _myLocation() async {
    setState(() => _busy = true);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _snack('Turn on location services');
        return;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        _snack('Location permission denied');
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
          locationSettings:
          const LocationSettings(accuracy: LocationAccuracy.high));
      final p = LatLng(pos.latitude, pos.longitude);
      _map.move(p, 17);
      await _reverse(p);
    } catch (e) {
      _snack('Could not get location: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pick delivery location')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _find(),
            decoration: InputDecoration(
              hintText: 'Search area or street',
              border: const OutlineInputBorder(),
              isDense: true,
              suffixIcon:
              IconButton(icon: const Icon(Icons.search), onPressed: _find),
            ),
          ),
        ),
        Expanded(
          child: Stack(children: [
            FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: _pin,
                initialZoom: 14,
                onTap: (_, p) => _reverse(p),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.ganesh.califnco_app',
                ),
                MarkerLayer(markers: [
                  Marker(
                    point: _pin,
                    width: 40,
                    height: 40,
                    child: const Icon(Icons.location_pin,
                        color: Colors.red, size: 40),
                  ),
                ]),
              ],
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: FloatingActionButton.small(
                onPressed: _busy ? null : _myLocation,
                child: const Icon(Icons.my_location),
              ),
            ),
          ]),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              Text(_busy ? 'Finding address...' : _address,
                  maxLines: 3, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton(
                  onPressed: _busy
                      ? null
                      : () => Navigator.pop(context, {
                    'address': _address,
                    'lat': _pin.latitude,
                    'lng': _pin.longitude,
                  }),
                  child: const Text('Use this location'),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}