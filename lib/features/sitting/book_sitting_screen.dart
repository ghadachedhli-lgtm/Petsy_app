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
import '../../data/models/pet_sitter.dart';
import '../../providers/booking_provider.dart';
import '../../providers/pet_provider.dart';
import '../../providers/services_provider.dart';

class BookSittingScreen extends StatefulWidget {
  final String sitterId;

  const BookSittingScreen({super.key, required this.sitterId});

  @override
  State<BookSittingScreen> createState() => _BookSittingScreenState();
}

class _BookSittingScreenState extends State<BookSittingScreen> {
  final TextEditingController _notesCtrl = TextEditingController();
  DateTimeRange? _dateRange;
  SittingLocationType? _locationType;
  PetDetailsInput? _petInput;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    final cleanToday = DateTime(today.year, today.month, today.day);
    _dateRange = DateTimeRange(start: cleanToday, end: cleanToday);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final sitter = context.read<ServicesProvider>().sitterById(
        widget.sitterId,
      );
      if (sitter != null) {
        setState(() {
          _locationType = sitter.supportsAtSitterHome
              ? SittingLocationType.atSitterHome
              : SittingLocationType.atMyHome;
        });
      }
    });
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  int get _daysCount {
    if (_dateRange == null) return 1;
    return _dateRange!.end.difference(_dateRange!.start).inDays + 1;
  }

  bool _rangeHasBlockedDate(DateTimeRange range, PetSitter sitter) {
    for (
      var d = range.start;
      !d.isAfter(range.end);
      d = d.add(const Duration(days: 1))
    ) {
      if (sitter.blockedDateIsos.contains(formatDateIso(d))) {
        return true;
      }
    }
    return false;
  }

  Future<void> _pickDateRange(PetSitter sitter) async {
    final today = DateTime.now();
    final cleanToday = DateTime(today.year, today.month, today.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: cleanToday,
      lastDate: cleanToday.add(const Duration(days: 90)),
      initialDateRange: _dateRange,
    );
    if (picked == null || !mounted) return;
    if (_rangeHasBlockedDate(picked, sitter)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Selected range includes an unavailable date for this sitter.',
          ),
        ),
      );
      return;
    }
    setState(() => _dateRange = picked);
  }

  Future<void> _submit(PetSitter sitter) async {
    final pet = _petInput;
    if (_submitting ||
        _dateRange == null ||
        _locationType == null ||
        pet == null ||
        !pet.isValid) {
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
    final atMyHome = _locationType == SittingLocationType.atMyHome;
    final days = _daysCount;
    final extraFee = atMyHome ? sitter.homeVisitFeeTnd : 0.0;
    final total = Booking.calculateTotal(
      servicePriceTnd: sitter.pricePerDayTnd,
      atHome: atMyHome,
      days: days,
      atHomeFee: sitter.homeVisitFeeTnd,
    );

    final booking = Booking(
      id: id,
      type: BookingType.petSitting,
      providerId: sitter.id,
      providerName: sitter.name,
      providerPhone: sitter.phone,
      serviceName: 'Pet sitting',
      petId: petId,
      petName: pet.name.trim(),
      petSpecies: pet.speciesLabel,
      petAge: pet.age?.trim().isEmpty ?? true ? null : pet.age!.trim(),
      petNotes: pet.notes?.trim().isEmpty ?? true ? null : pet.notes!.trim(),
      startDateIso: formatDateIso(_dateRange!.start),
      endDateIso: formatDateIso(_dateRange!.end),
      timeSlot: 'Full day',
      locationAddress: atMyHome ? 'At your home' : sitter.area,
      atHome: atMyHome,
      sittingLocation: _locationType,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      servicePriceTnd: sitter.pricePerDayTnd,
      extraFeeTnd: extraFee,
      daysCount: days,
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
    final sitter = context.watch<ServicesProvider>().sitterById(
      widget.sitterId,
    );
    if (sitter == null) {
      return const Scaffold(body: Center(child: Text('Sitter not found.')));
    }

    final days = _daysCount;
    final atMyHome = _locationType == SittingLocationType.atMyHome;
    final extraFee = atMyHome ? sitter.homeVisitFeeTnd : 0.0;
    final total = Booking.calculateTotal(
      servicePriceTnd: sitter.pricePerDayTnd,
      atHome: atMyHome,
      days: days,
      atHomeFee: sitter.homeVisitFeeTnd,
    );

    final rangeLabel = _dateRange == null
        ? 'Choose dates'
        : '${formatDateRange(formatDateIso(_dateRange!.start), formatDateIso(_dateRange!.end))} ($days ${days == 1 ? 'day' : 'days'})';

    final canContinue = _petInput != null && !_submitting;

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
        title: const Text(
          AppStrings.bookSittingTitle,
          style: TextStyle(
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
                  type: BookingType.petSitting,
                  title: sitter.name,
                  subtitle: '${sitter.area} · ${sitter.availabilitySummary}',
                  priceTnd: sitter.pricePerDayTnd,
                  priceSuffix: AppStrings.perDay,
                ),
                const SizedBox(height: 18),

                const Text(
                  AppStrings.selectDates,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => _pickDateRange(sitter),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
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
                    child: Row(
                      children: [
                        const Icon(
                          Icons.date_range_outlined,
                          color: AppColors.blue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            rangeLabel,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Text(
                          'Change',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                const Text(
                  AppStrings.sittingLocationTitle,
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
                    if (sitter.supportsAtSitterHome)
                      ChoiceChip(
                        label: const Text(AppStrings.filterAtSitterHome),
                        selected:
                            _locationType == SittingLocationType.atSitterHome,
                        selectedColor: AppColors.ink,
                        backgroundColor: AppColors.surface,
                        labelStyle: TextStyle(
                          color:
                              _locationType == SittingLocationType.atSitterHome
                              ? Colors.white
                              : AppColors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => setState(
                          () =>
                              _locationType = SittingLocationType.atSitterHome,
                        ),
                      ),
                    if (sitter.supportsAtMyHome)
                      ChoiceChip(
                        label: Text(
                          '${AppStrings.filterAtMyHome} (+${formatCurrency(sitter.homeVisitFeeTnd)})',
                        ),
                        selected: _locationType == SittingLocationType.atMyHome,
                        selectedColor: AppColors.ink,
                        backgroundColor: AppColors.surface,
                        labelStyle: TextStyle(
                          color: _locationType == SittingLocationType.atMyHome
                              ? Colors.white
                              : AppColors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => setState(
                          () => _locationType = SittingLocationType.atMyHome,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),

                PetDetailsForm(onChanged: (v) => setState(() => _petInput = v)),
                const SizedBox(height: 14),

                TextField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: AppStrings.notesLabel,
                    hintText: AppStrings.notesHint,
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                PriceSummaryCard(
                  primaryLabel:
                      '${formatCurrency(sitter.pricePerDayTnd)} × $days ${days == 1 ? 'day' : 'days'}',
                  primaryAmountTnd: sitter.pricePerDayTnd * days,
                  extraLabel: atMyHome ? AppStrings.homeVisitFeeLabel : null,
                  extraAmountTnd: extraFee,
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
                  onPressed: canContinue ? () => _submit(sitter) : null,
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
