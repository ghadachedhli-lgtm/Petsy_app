import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/services/location_service.dart';
import '../../providers/vet_provider.dart';
import '../home/home_shell.dart';

/// Explains why the app needs the location, asks the permission,
/// then shows the map. Skipped automatically if already granted.
class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  final _location = LocationService();
  bool _checking = true;
  bool _granted = false;
  bool _requesting = false;
  String? _message;
  LocationFailure? _failure;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final ok = await _location.hasPermission();
    if (!mounted) return;
    setState(() {
      _granted = ok;
      _checking = false;
    });
  }

  Future<void> _allow() async {
    setState(() {
      _requesting = true;
      _message = null;
    });
    try {
      await _location.requestAndGetPosition();
      if (!mounted) return;
      await context.read<VetProvider>().load();
      if (!mounted) return;
      setState(() {
        _requesting = false;
        _failure = null;
        _message = null;
        _granted = true;
      });
    } on LocationException catch (e) {
      if (!mounted) return;
      setState(() {
        _requesting = false;
        _failure = e.failure;
        _message = e.message;
        _granted = false;
      });
    }
  }

  Future<void> _continueWithDefaultLocation() async {
    setState(() => _requesting = true);
    await context.read<VetProvider>().load();
    if (!mounted) return;
    setState(() {
      _requesting = false;
      _granted = true;
    });
  }

  Future<void> _openSettings() async {
    if (_failure == LocationFailure.serviceDisabled) {
      await _location.openLocationSettings();
    } else {
      await _location.openAppSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_granted) return const HomeShell();

    final needsSettings =
        _failure == LocationFailure.deniedForever || _failure == LocationFailure.serviceDisabled;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 132,
                height: 132,
                decoration: const BoxDecoration(color: AppColors.skyLight, shape: BoxShape.circle),
                child: const Icon(Icons.location_on, size: 64, color: AppColors.ink),
              ),
              const SizedBox(height: 32),
              const Text('Find vets near you',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              const Text(
                'Allow Petsy to use your location to show where you are on the map and list the closest veterinary clinics.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.inkSecondary, height: 1.5),
              ),
              if (_message != null) ...[
                const SizedBox(height: 16),
                Text(_message!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.danger)),
              ],
              const Spacer(),
              PrimaryButton(
                label: needsSettings ? 'Open settings' : 'Allow location access',
                loading: _requesting,
                onPressed: needsSettings ? _openSettings : _allow,
              ),
              if (needsSettings)
                TextButton(onPressed: _allow, child: const Text('I enabled it, try again')),
              TextButton(
                onPressed: _requesting ? null : _continueWithDefaultLocation,
                child: const Text('Use default location (La Marsa, Tunis)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
