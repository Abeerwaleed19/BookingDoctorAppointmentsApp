import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../model/hospital_model.dart';
import '../network/hospital_service.dart';
import '../wedgits/hospital_card.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final Stream<List<HospitalModel>> _hospitalsStream =
  HospitalService.hospitals();
  final MapController _map = MapController();
  final PageController _pageController = PageController(viewportFraction: 0.88);
  final TextEditingController _searchController = TextEditingController();
  String query = '';
  String? _focusedId;

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    _map.dispose();
    super.dispose();
  }

  void _moveTo(HospitalModel h, {double zoom = 15}) {
    try {
      _map.move(LatLng(h.lat, h.lng), zoom);
    } catch (_) {}
  }

  void _focus(int i, List<HospitalModel> list) {
    setState(() => _focusedId = list[i].id);
    if (_pageController.hasClients && _pageController.page?.round() != i) {
      _pageController.animateToPage(
        i,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
    _moveTo(list[i]);
  }

  void _showAll(List<HospitalModel> list) {
    setState(() => _focusedId = null);
    if (list.isEmpty) return;
    try {
      if (list.length == 1) {
        _moveTo(list.first, zoom: 13);
      } else {
        _map.fitCamera(
          CameraFit.coordinates(
            coordinates: [for (final h in list) LatLng(h.lat, h.lng)],
            padding: const EdgeInsets.fromLTRB(60, 120, 60, 280),
            maxZoom: 15,
          ),
        );
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<List<HospitalModel>>(
        stream: _hospitalsStream,
        builder: (context, snapshot) {
          final all = snapshot.data ?? [];
          final searchQuery = query.trim().toLowerCase();

          final list = all.where((h) {
            final name = h.name.toLowerCase();
            final address = h.address.toLowerCase();

            return name.contains(searchQuery) ||
                address.contains(searchQuery);
          }).toList();
          final focused = _focusedId == null
              ? null
              : list.where((h) => h.id == _focusedId).firstOrNull;

          final visible = focused != null ? [focused] : list;

          final markers = <Marker>[
            for (final h in visible)
              Marker(
                point: LatLng(h.lat, h.lng),
                width: 60,
                height: 80,
                alignment: Alignment.topCenter,
                child: GestureDetector(
                  onTap: () => _focus(list.indexOf(h), list),
                  child: AnimatedScale(
                    scale: focused != null ? 1.25 : 1.0,
                    alignment: Alignment.bottomCenter,
                    duration: Duration(milliseconds: 250),
                    curve: Curves.easeOutBack,
                    child: _HospitalPin(image: h.image),
                  ),
                ),
              ),
          ];

          final target = list.isNotEmpty
              ? LatLng(list.first.lat, list.first.lng)
              : const LatLng(30.0444, 31.2357);

          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: MapOptions(
                  initialCenter: target,
                  initialZoom: 12,
                  onTap: (_, _) {
                    if (_focusedId != null) _showAll(list);
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.healthpal.app',
                  ),
                  MarkerLayer(markers: markers),
                ],
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) {
                            setState(() {
                              query = value.trim();
                              _focusedId = null;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: "Search Hospital Location ...",
                            hintStyle: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF9AA0A6),
                            ),
                            prefixIcon: Icon(Icons.search, size: 20, color: Colors.grey),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                      if (focused != null) ...[
                        SizedBox(height: 10),
                        ActionChip(
                          backgroundColor: Colors.white,
                          elevation: 2,
                          avatar: Icon(Icons.map_outlined, size: 18, color: Colors.grey),
                          label: Text("Show all"),
                          onPressed: () => _showAll(list),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (list.isNotEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 12,
                  child: SizedBox(
                    height: 320,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: list.length,
                      onPageChanged: (i) {
                        if (_focusedId != null) {
                          setState(() => _focusedId = list[i].id);
                        }
                        _moveTo(list[i]);
                      },
                      itemBuilder: (context, i) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: HospitalCard(
                            hospital: list[i],
                            onTap: () => _focus(i, list),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _HospitalPin extends StatelessWidget {
  final String image;
  const _HospitalPin({required this.image});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 46,
          height: 46,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Color(0xFF1F2A3C),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 6,
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              image,
              width: 40,
              height: 40,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -9),
          child: Icon(
            Icons.arrow_drop_down,
            size: 28,
            color: Color(0xFF1F2A3C),
          ),
        ),
      ],
    );
  }
}
