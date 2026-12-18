import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme.dart';
import '../../core/widgets/profile_menu_tile.dart';
import '../../data/models/pet.dart';
import '../../providers/home_tab_provider.dart';
import '../../providers/pet_provider.dart';
import '../onboarding/onboarding_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _signingOut = false;

  Future<void> _showPetDialog(BuildContext context, {Pet? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final otherCtrl = TextEditingController(text: existing?.speciesOther ?? '');
    final ageCtrl = TextEditingController(text: existing?.age ?? '');
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    var type = existing?.type ?? PetType.cat;
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(existing == null ? AppStrings.addPet : 'Edit pet'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: AppStrings.petNameLabel,
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PetType>(
                    initialValue: type,
                    decoration: const InputDecoration(
                      labelText: AppStrings.petTypeLabel,
                    ),
                    items: const [
                      DropdownMenuItem(value: PetType.cat, child: Text('Cat')),
                      DropdownMenuItem(value: PetType.dog, child: Text('Dog')),
                      DropdownMenuItem(
                        value: PetType.other,
                        child: Text('Other'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setLocal(() => type = v);
                    },
                  ),
                  if (type == PetType.other) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: otherCtrl,
                      decoration: const InputDecoration(
                        labelText: AppStrings.petOtherSpeciesLabel,
                      ),
                      validator: (v) =>
                          (type == PetType.other &&
                              (v == null || v.trim().isEmpty))
                          ? 'Enter species'
                          : null,
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: ageCtrl,
                    decoration: const InputDecoration(
                      labelText: AppStrings.petAgeLabel,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(
                      labelText: AppStrings.petNotesLabel,
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: () async {
                  await context.read<PetProvider>().removePet(existing.id);
                  if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
                },
                style: TextButton.styleFrom(foregroundColor: AppColors.danger),
                child: const Text('Delete'),
              ),
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                await context.read<PetProvider>().upsertPet(
                  existingId: existing?.id,
                  name: nameCtrl.text,
                  type: type,
                  speciesOther: otherCtrl.text,
                  age: ageCtrl.text,
                  notes: notesCtrl.text,
                );
                if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmAndLogout() async {
    if (_signingOut) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          "You'll need to sign in again to manage your bookings.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text(AppStrings.logOut),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _signingOut = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kHasSeenOnboardingKey, false);
      if (!mounted) return;
      context.read<HomeTabProvider>().setIndex(0);
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        (_) => false,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _signingOut = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not log out. Please try again.')),
      );
    }
  }

  void _showInfoSheet(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final petProvider = context.watch<PetProvider>();

    return ColoredBox(
      color: AppColors.surfaceMuted,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Colored header (matching Image A)
            Container(
              color: AppColors.sky,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                MediaQuery.of(context).padding.top + 18,
                AppSpacing.pageHorizontal,
                24,
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Center(
                      child: Text(
                        'P',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.blue,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Petsy Member',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          '+216 20 000 000',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                20,
                AppSpacing.pageHorizontal,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // My pets card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.card),
                      boxShadow: AppShadows.soft,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                AppStrings.myPetsTitle,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _showPetDialog(context),
                              child: const Text(
                                'Manage',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.blue,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final pet in petProvider.pets)
                              ActionChip(
                                avatar: const Icon(
                                  Icons.pets,
                                  size: 16,
                                  color: AppColors.blue,
                                ),
                                label: Text(pet.displayLabel),
                                backgroundColor: AppColors.skyLight,
                                side: BorderSide.none,
                                labelStyle: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: AppColors.ink,
                                ),
                                onPressed: () =>
                                    _showPetDialog(context, existing: pet),
                              ),
                            _DashedAddChip(
                              onTap: () => _showPetDialog(context),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Settings list card
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadii.card),
                      boxShadow: AppShadows.soft,
                    ),
                    child: Column(
                      children: [
                        ProfileMenuTile(
                          icon: Icons.notifications_none_rounded,
                          tintColor: AppColors.blue,
                          title: 'Notifications',
                          subtitle: 'Booking reminders & updates',
                          onTap: () => _showInfoSheet(
                            'Notifications',
                            'Booking status reminders are enabled.',
                          ),
                        ),
                        const Divider(
                          height: 1,
                          indent: 64,
                          color: AppColors.line,
                        ),
                        ProfileMenuTile(
                          icon: Icons.language_rounded,
                          tintColor: AppColors.groomingGreen,
                          title: 'Language',
                          subtitle: 'English',
                          onTap: () => _showInfoSheet(
                            'Language',
                            'Petsy is currently set to English.',
                          ),
                        ),
                        const Divider(
                          height: 1,
                          indent: 64,
                          color: AppColors.line,
                        ),
                        ProfileMenuTile(
                          icon: Icons.help_outline_rounded,
                          tintColor: AppColors.sittingOrange,
                          title: 'Help & support',
                          subtitle: 'FAQs & contact',
                          onTap: () => _showInfoSheet(
                            'Help & support',
                            'For assistance with any booking, contact support@petsy.tn.',
                          ),
                        ),
                        const Divider(
                          height: 1,
                          indent: 64,
                          color: AppColors.line,
                        ),
                        ProfileMenuTile(
                          icon: Icons.info_outline_rounded,
                          tintColor: AppColors.inkSecondary,
                          title: AppStrings.aboutPetsy,
                          onTap: () => _showInfoSheet(
                            AppStrings.aboutPetsy,
                            AppStrings.aboutPetsyBody,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Full-width Log out button
                  SizedBox(
                    height: 54,
                    child: FilledButton.icon(
                      onPressed: _signingOut ? null : _confirmAndLogout,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red.shade50,
                        foregroundColor: AppColors.danger,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      icon: _signingOut
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.danger,
                              ),
                            )
                          : const Icon(Icons.logout_rounded, size: 20),
                      label: const Text(AppStrings.logOut),
                    ),
                  ),
                  if (kDebugMode) ...[
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: _confirmAndLogout,
                      child: const Text(
                        'Debug: Replay onboarding',
                        style: TextStyle(fontSize: 12, color: AppColors.blue),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Text(
                    'Petsy · Version 1.0.0',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.inkSecondary,
                    ),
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

class _DashedAddChip extends StatelessWidget {
  final VoidCallback onTap;

  const _DashedAddChip({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedBorderPainter(color: AppColors.blue),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            '+ Add',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.blue,
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  const _DashedBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(20),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const dashWidth = 5.0;
    const dashSpace = 3.0;
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final next = (dist + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), paint);
        dist += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
