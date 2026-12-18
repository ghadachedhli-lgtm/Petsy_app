import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/router/app_routes.dart';
import '../../core/theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/booking_summary_card.dart';
import '../../core/widgets/pet_details_form.dart';
import '../../core/widgets/price_summary_card.dart';
import '../../data/models/booking.dart';
import '../../providers/booking_provider.dart';
import '../../providers/pet_provider.dart';

class BookingScreenArgs {
  final BookingType type;
  final String providerId;
  final String providerName;
  final String? providerPhone;
  final String locationAddress;
  final String serviceName;
  final int durationMinutes;
  final double servicePriceTnd;
  final bool supportsAtHome;

  const BookingScreenArgs({
    required this.type,
    required this.providerId,
    required this.providerName,
    this.providerPhone,
    required this.locationAddress,
    required this.serviceName,
    required this.durationMinutes,
    required this.servicePriceTnd,
    required this.supportsAtHome,
  });
}

class BookingScreen extends StatefulWidget {
  final BookingScreenArgs args;

  const BookingScreen({super.key, required this.args});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const _timeSlots = ['09:00', '10:30', '14:00', '16:30', '18:00'];

  late final List<DateTime> _dates;
  int _selectedDateIndex = 0;
  String? _selectedTimeSlot;
  bool _atHome = false;
  PetDetailsInput? _petInput;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _dates = List.generate(
      7,
      (i) =>
          DateTime(today.year, today.month, today.day).add(Duration(days: i)),
    );
  }

  bool _isSlotInPast(DateTime date, String slot) {
    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    if (!isToday) return false;
    final parts = slot.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return hour < now.hour || (hour == now.hour && minute <= now.minute);
  }

  Future<void> _submit() async {
    final pet = _petInput;
    if (_selectedTimeSlot == null ||
        pet == null ||
        !pet.isValid ||
        _submitting) {
      return;
    }

    setState(() => _submitting = true);
    var petId = pet.existingPetId ?? '';
    if (pet.saveForNextTime) {
      final saved = await context.read<PetProvider>().upsertPet(
        existingId: pet.existingPetId,
        name: pet.name,
        type: pet.type,
        speciesOther: pet.speciesOther,
        age: pet.age,
        notes: pet.notes,
      );
      petId = saved.id;
    }
    if (!mounted) return;

    final bp = context.read<BookingProvider>();
    final id = await bp.generateId();
    final dateIso = formatDateIso(_dates[_selectedDateIndex]);
    final atHomeFee = _atHome ? Booking.defaultAtHomeFeeTnd : 0.0;
    final total = Booking.calculateTotal(
      servicePriceTnd: widget.args.servicePriceTnd,
      atHome: _atHome,
    );

    final booking = Booking(
      id: id,
      type: widget.args.type,
      providerId: widget.args.providerId,
      providerName: widget.args.providerName,
      providerPhone: widget.args.providerPhone,
      serviceName: widget.args.serviceName,
      petId: petId,
      petName: pet.name.trim(),
      petSpecies: pet.speciesLabel,
      petAge: pet.age?.trim().isEmpty ?? true ? null : pet.age!.trim(),
      petNotes: pet.notes?.trim().isEmpty ?? true ? null : pet.notes!.trim(),
      startDateIso: dateIso,
      timeSlot: _selectedTimeSlot!,
      locationAddress: _atHome ? 'At your home' : widget.args.locationAddress,
      atHome: _atHome,
      servicePriceTnd: widget.args.servicePriceTnd,
      extraFeeTnd: atHomeFee,
      totalTnd: total,
      status: BookingStatus.pending,
      createdAt: DateTime.now(),
    );

    await bp.addBooking(booking);
    if (!mounted) return;
    setState(() => _submitting = false);

    Navigator.of(
      context,
    ).pushReplacementNamed(AppRoutes.bookingConfirmation, arguments: booking);
  }

  @override
  Widget build(BuildContext context) {
    final bp = context.watch<BookingProvider>();
    final selectedDate = _dates[_selectedDateIndex];
    final dateIso = formatDateIso(selectedDate);
    final total = Booking.calculateTotal(
      servicePriceTnd: widget.args.servicePriceTnd,
      atHome: _atHome,
    );
    final typeLabel = widget.args.type == BookingType.grooming
        ? 'Grooming'
        : 'Vet';
    final canContinue =
        _selectedTimeSlot != null && _petInput != null && !_submitting;

    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      appBar: AppBar(
        backgroundColor: AppColors.surfaceMuted,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 64,
        leading: Center(
          child: Material(
            color: AppColors.surface,
            shape: const CircleBorder(),
            elevation: 1,
            shadowColor: const Color(0x14000000),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).pop(),
              child: const SizedBox(
                width: 40,
                height: 40,
                child: Icon(Icons.arrow_back, size: 20, color: AppColors.ink),
              ),
            ),
          ),
        ),
        title: Text(
          widget.args.type == BookingType.grooming
              ? AppStrings.bookGroomingTitle
              : AppStrings.bookVetTitle,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                BookingSummaryCard(
                  type: widget.args.type,
                  title: widget.args.serviceName,
                  subtitle: '$typeLabel · ${widget.args.durationMinutes} min',
                  priceTnd: widget.args.servicePriceTnd,
                ),
                const SizedBox(height: 18),

                const Text(
                  AppStrings.selectDate,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < _dates.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        _DarkPillChip(
                          label: formatRelativeDateChip(_dates[i], i),
                          selected: _selectedDateIndex == i,
                          onTap: () => setState(() {
                            _selectedDateIndex = i;
                            _selectedTimeSlot = null;
                          }),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                const Text(
                  AppStrings.selectTime,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final slot in _timeSlots)
                      Builder(
                        builder: (context) {
                          final disabled =
                              _isSlotInPast(selectedDate, slot) ||
                              bp.isSlotBooked(
                                providerId: widget.args.providerId,
                                dateIso: dateIso,
                                timeSlot: slot,
                              );
                          return _DarkPillChip(
                            label: slot,
                            selected: _selectedTimeSlot == slot,
                            disabled: disabled,
                            onTap: disabled
                                ? null
                                : () =>
                                      setState(() => _selectedTimeSlot = slot),
                          );
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 18),

                if (widget.args.supportsAtHome) ...[
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0A000000),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: SwitchListTile(
                      value: _atHome,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.blue,
                      onChanged: (v) => setState(() => _atHome = v),
                      title: const Text(
                        AppStrings.atHomeService,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Text(
                        '${AppStrings.atHomeSubtitle} · +${formatCurrency(Booking.defaultAtHomeFeeTnd)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.inkSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],

                PetDetailsForm(onChanged: (v) => setState(() => _petInput = v)),
                const SizedBox(height: 14),

                PriceSummaryCard(
                  primaryLabel: AppStrings.serviceLabel,
                  primaryAmountTnd: widget.args.servicePriceTnd,
                  extraLabel: _atHome ? AppStrings.atHomeFeeLabel : null,
                  extraAmountTnd: _atHome ? Booking.defaultAtHomeFeeTnd : 0,
                  totalTnd: total,
                ),
                const SizedBox(height: 12),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.payments_outlined,
                        color: AppColors.blue,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppStrings.cashPaymentNote,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.inkSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: canContinue ? _submit : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: _submitting
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text(AppStrings.continueButton),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DarkPillChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool disabled;
  final VoidCallback? onTap;

  const _DarkPillChip({
    required this.label,
    required this.selected,
    this.disabled = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: disabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: disabled
              ? AppColors.line.withValues(alpha: 0.45)
              : (selected ? AppColors.ink : AppColors.surface),
          borderRadius: BorderRadius.circular(24),
          boxShadow: selected || disabled
              ? null
              : const [
                  BoxShadow(
                    color: Color(0x08000000),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: disabled
                ? AppColors.inkSecondary
                : (selected ? Colors.white : AppColors.ink),
          ),
        ),
      ),
    );
  }
}
