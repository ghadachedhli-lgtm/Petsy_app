import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../data/models/vet.dart';
import '../../providers/auth_provider.dart';
import '../../providers/vet_provider.dart';

class FindVetScreen extends StatefulWidget {
  const FindVetScreen({super.key});

  @override
  State<FindVetScreen> createState() => _FindVetScreenState();
}

class _FindVetScreenState extends State<FindVetScreen> {
  final MapController _map = MapController();
  String? _selectedVetId;

  @override
  void initState() {
    super.initState();
    final vets = context.read<VetProvider>();
    if (vets.status == VetStatus.idle) {
      WidgetsBinding.instance.addPostFrameCallback((_) => vets.load());
    }
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  List<Marker> _markers(List<Vet> vets, LatLng userPos) => [
        Marker(
          point: userPos,
          width: 24,
          height: 24,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.blue,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [BoxShadow(color: Color(0x44000000), blurRadius: 6)],
            ),
          ),
        ),
        for (final v in vets)
          Marker(
            point: LatLng(v.lat, v.lng),
            width: 40,
            height: 40,
            child: GestureDetector(
              onTap: () => _focusVet(v),
              child: Icon(
                Icons.location_on,
                size: _selectedVetId == v.id ? 40 : 34,
                color: _selectedVetId == v.id ? AppColors.danger : AppColors.blue,
              ),
            ),
          ),
      ];

  void _focusVet(Vet v) {
    setState(() => _selectedVetId = v.id);
    _map.move(LatLng(v.lat, v.lng), 16);
  }

  void _recenter(VetProvider vp) {
    final p = vp.position;
    if (p == null) return;
    _map.move(LatLng(p.latitude, p.longitude), 14);
  }

  @override
  Widget build(BuildContext context) {
    final vp = context.watch<VetProvider>();
    final pos = vp.position;

    return Scaffold(
      body: Stack(
        children: [
          if (pos == null)
            const Center(child: CircularProgressIndicator())
          else
            FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: LatLng(pos.latitude, pos.longitude),
                initialZoom: 14,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.petsy_app',
                ),
                MarkerLayer(
                  markers: _markers(vp.vets, LatLng(pos.latitude, pos.longitude)),
                ),
              ],
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  _RoundButton(
                    icon: Icons.logout,
                    onTap: () => context.read<AuthProvider>().logout(),
                  ),
                  const Spacer(),
                  _RoundButton(icon: Icons.my_location, onTap: () => _recenter(vp)),
                ],
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.38,
            minChildSize: 0.14,
            maxChildSize: 0.85,
            builder: (context, scroll) => Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 16)],
              ),
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.line,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Text('Vets near you',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const Spacer(),
                      if (vp.status == VetStatus.ready)
                        Text('${vp.vets.length} found',
                            style: const TextStyle(color: AppColors.inkSecondary)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ..._content(vp),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(VetProvider vp) {
    switch (vp.status) {
      case VetStatus.idle:
      case VetStatus.loading:
        return const [
          Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        ];
      case VetStatus.error:
        return [
          Text(vp.error ?? 'Something went wrong.',
              style: const TextStyle(color: AppColors.danger)),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: vp.load, child: const Text('Try again')),
        ];
      case VetStatus.ready:
        if (vp.vets.isEmpty) {
          return const [
            Padding(
              padding: EdgeInsets.all(16),
              child: Text('No veterinary clinic found within 5 km.',
                  style: TextStyle(color: AppColors.inkSecondary)),
            ),
          ];
        }
        return [for (final v in vp.vets) _VetCard(vet: v, onTap: () => _focusVet(v))];
    }
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        elevation: 3,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: 44, height: 44, child: Icon(icon, size: 20)),
        ),
      );
}

class _VetCard extends StatelessWidget {
  final Vet vet;
  final VoidCallback onTap;
  const _VetCard({required this.vet, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final open = vet.openNow;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.skyLight,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.local_hospital_outlined),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vet.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 3),
                    Text('${vet.distanceKm.toStringAsFixed(1)} km · ${vet.address}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: AppColors.inkSecondary)),
                    if (vet.rating != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 14, color: Color(0xFFF5A623)),
                          const SizedBox(width: 3),
                          Text(vet.rating!.toStringAsFixed(1),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (open != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (open ? AppColors.success : AppColors.inkSecondary)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    open ? 'Open' : 'Closed',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: open ? AppColors.success : AppColors.inkSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
