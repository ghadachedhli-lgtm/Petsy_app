import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme.dart';
import '../../data/models/booking.dart';
import '../../data/models/pet.dart';
import '../../providers/booking_provider.dart';
import 'booking_confirmation_screen.dart';

class BookingScreen extends StatefulWidget {
  final BookingType type;
  final String placeId;
  final String placeName;
  final String serviceName;
  final int durationMinutes;
  final double servicePriceTnd;
  final bool supportsAtHome;

  const BookingScreen({
    super.key,
    required this.type,
    required this.placeId,
    required this.placeName,
    required this.serviceName,
    required this.durationMinutes,
    required this.servicePriceTnd,
    required this.supportsAtHome,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  static const _timeSlots = ['09:00', '10:30', '14:00', '16:30', '18:00'];

  late final List<DateTime> _dates;
  int _selectedDateIndex = 0;
  String? _selectedTimeSlot;
  bool _atHome = false;
  Pet _selectedPet = mockPets.first;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _dates = List.generate(
      7,
      (i) => DateTime(today.year, today.month, today.day).add(Duration(days: i)),
    );
  }

  String _formatDateIso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _formatDateChip(DateTime d, int index) {
    if (index == 0) return 'Today';
    if (index == 1) return 'Tomorrow';
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${weekdays[d.weekday - 1]}, ${d.day} ${months[d.month - 1]}';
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

  Future<void> _pickPet() async {
    final picked = await showModalBottomSheet<Pet>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select your pet',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              for (final pet in mockPets)
                ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.skyLight,
                    child: const Icon(Icons.pets, color: AppColors.blue),
                  ),
                  title: Text(pet.displayLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: pet.breed != null ? Text(pet.breed!) : null,
                  trailing: pet.id == _selectedPet.id
                      ? const Icon(Icons.check_circle, color: AppColors.blue)
                      : null,
                  onTap: () => Navigator.of(context).pop(pet),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && mounted) {
      setState(() => _selectedPet = picked);
    }
  }

  Future<void> _submit() async {
    if (_selectedTimeSlot == null) return;
    setState(() => _submitting = true);

    final dateIso = _formatDateIso(_dates[_selectedDateIndex]);
    final atHomeFee = _atHome ? Booking.defaultAtHomeFeeTnd : 0.0;
    final total = Booking.calculateTotal(
      servicePriceTnd: widget.servicePriceTnd,
      atHome: _atHome,
    );

    final booking = Booking(
      id: 'bk-${DateTime.now().millisecondsSinceEpoch}',
      type: widget.type,
      placeId: widget.placeId,
      placeName: widget.placeName,
      serviceName: widget.serviceName,
      durationMinutes: widget.durationMinutes,
      dateIso: dateIso,
      timeSlot: _selectedTimeSlot!,
      petName: _selectedPet.name,
      petSpecies: _selectedPet.species,
      atHome: _atHome,
      servicePriceTnd: widget.servicePriceTnd,
      atHomeFeeTnd: atHomeFee,
      totalTnd: total,
    );

    await context.read<BookingProvider>().addBooking(booking);
    if (!mounted) return;
    setState(() => _submitting = false);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => BookingConfirmationScreen(booking: booking),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bp = context.watch<BookingProvider>();
    final selectedDate = _dates[_selectedDateIndex];
    final dateIso = _formatDateIso(selectedDate);
    final total = Booking.calculateTotal(
      servicePriceTnd: widget.servicePriceTnd,
      atHome: _atHome,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          widget.type == BookingType.grooming
              ? AppStrings.bookGroomingTitle
              : AppStrings.bookVetTitle,
          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // Summary card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.skyLight.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.sky),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    widget.type == BookingType.grooming
                        ? Icons.content_cut
                        : Icons.local_hospital_outlined,
                    color: AppColors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.serviceName,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.placeName} · ${widget.durationMinutes} min',
                        style: const TextStyle(fontSize: 13, color: AppColors.inkSecondary),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${widget.servicePriceTnd.toStringAsFixed(0)} ${AppStrings.currency}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.blue,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Date selector
          const Text(
            AppStrings.selectDate,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < _dates.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(_formatDateChip(_dates[i], i)),
                    selected: _selectedDateIndex == i,
                    selectedColor: AppColors.blue,
                    labelStyle: TextStyle(
                      color: _selectedDateIndex == i ? Colors.white : AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                    backgroundColor: AppColors.surface,
                    side: BorderSide(
                      color: _selectedDateIndex == i ? AppColors.blue : AppColors.line,
                    ),
                    onSelected: (_) => setState(() {
                      _selectedDateIndex = i;
                      _selectedTimeSlot = null;
                    }),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Time slot selector
          const Text(
            AppStrings.selectTime,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final slot in _timeSlots)
                Builder(
                  builder: (context) {
                    final disabled = _isSlotInPast(selectedDate, slot) ||
                        bp.isSlotBooked(
                          placeId: widget.placeId,
                          dateIso: dateIso,
                          timeSlot: slot,
                        );
                    final selected = _selectedTimeSlot == slot;
                    return ChoiceChip(
                      label: Text(slot),
                      selected: selected,
                      selectedColor: AppColors.blue,
                      backgroundColor: AppColors.surface,
                      disabledColor: AppColors.line.withValues(alpha: 0.4),
                      labelStyle: TextStyle(
                        color: disabled
                            ? AppColors.inkSecondary
                            : (selected ? Colors.white : AppColors.ink),
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(
                        color: selected ? AppColors.blue : AppColors.line,
                      ),
                      onSelected: disabled
                          ? null
                          : (_) => setState(() => _selectedTimeSlot = slot),
                    );
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),

          // At-home service toggle
          if (widget.supportsAtHome) ...[
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: SwitchListTile(
                value: _atHome,
                activeThumbColor: AppColors.blue,
                onChanged: (v) => setState(() => _atHome = v),
                title: const Text(
                  '${AppStrings.atHomeService} (+10 ${AppStrings.currency})',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                subtitle: const Text(
                  AppStrings.atHomeSubtitle,
                  style: TextStyle(fontSize: 13, color: AppColors.inkSecondary),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Pet selector row
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: _pickPet,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.skyLight,
                    child: Icon(Icons.pets, size: 18, color: AppColors.blue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          AppStrings.selectPet,
                          style: TextStyle(fontSize: 12, color: AppColors.inkSecondary),
                        ),
                        Text(
                          _selectedPet.displayLabel,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.inkSecondary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Price summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppStrings.priceSummary,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                _PriceRow(
                  label: AppStrings.serviceLabel,
                  value: '${widget.servicePriceTnd.toStringAsFixed(0)} ${AppStrings.currency}',
                ),
                if (_atHome) ...[
                  const SizedBox(height: 6),
                  _PriceRow(
                    label: AppStrings.atHomeFeeLabel,
                    value: '+${Booking.defaultAtHomeFeeTnd.toStringAsFixed(0)} ${AppStrings.currency}',
                  ),
                ],
                const Divider(height: 20, color: AppColors.line),
                Row(
                  children: [
                    const Text(
                      AppStrings.totalLabel,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const Spacer(),
                    Text(
                      '${total.toStringAsFixed(0)} ${AppStrings.currency}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.blue,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Cash payment info note
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.skyLight.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.payments_outlined, color: AppColors.blue, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppStrings.cashPaymentNote,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Continue button
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: (_selectedTimeSlot == null || _submitting) ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: Colors.white,
                shape: const StadiumBorder(),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              child: _submitting
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : const Text(AppStrings.continueButton),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;

  const _PriceRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: AppColors.inkSecondary)),
        const Spacer(),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
