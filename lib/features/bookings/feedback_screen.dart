import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/service_icon_badge.dart';
import '../../data/models/booking.dart';
import '../../providers/booking_provider.dart';

class FeedbackScreen extends StatefulWidget {
  final String bookingId;

  const FeedbackScreen({super.key, required this.bookingId});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();

  int _rating = 0;
  FeedbackType? _type;
  bool _submitting = false;

  @override
  void dispose() {
    _reasonCtrl.dispose();
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating == 0 || _type == null || _submitting) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    final feedback = BookingFeedback(
      rating: _rating,
      type: _type!,
      reason: _reasonCtrl.text.trim(),
      comment: _commentCtrl.text.trim(),
      createdAt: DateTime.now(),
    );

    final ok = await context.read<BookingProvider>().submitFeedback(
      widget.bookingId,
      feedback,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.feedbackSavedSnack)),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingProvider>().byId(widget.bookingId);
    if (booking == null || !booking.canLeaveFeedback) {
      return Scaffold(
        appBar: AppBar(title: const Text(AppStrings.feedbackTitle)),
        body: const Center(
          child: Text('Feedback is only available for completed bookings.'),
        ),
      );
    }

    final canSubmit = _rating > 0 && _type != null;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          AppStrings.feedbackTitle,
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  ServiceIconBadge(type: booking.type, size: 56),
                  const SizedBox(height: 14),
                  Text(
                    'How was ${booking.serviceName}?',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    booking.providerName,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 1; i <= 5; i++)
                        IconButton(
                          onPressed: () => setState(() => _rating = i),
                          icon: Icon(
                            i <= _rating
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 36,
                            color: i <= _rating
                                ? const Color(0xFFF5A623)
                                : AppColors.line,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Feedback type',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in FeedbackType.values)
                  ChoiceChip(
                    label: Text(
                      '${t.name[0].toUpperCase()}${t.name.substring(1)}',
                    ),
                    selected: _type == t,
                    selectedColor: AppColors.blue,
                    backgroundColor: AppColors.surface,
                    labelStyle: TextStyle(
                      color: _type == t ? Colors.white : AppColors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide(
                      color: _type == t ? AppColors.blue : AppColors.line,
                    ),
                    onSelected: (_) => setState(() => _type = t),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            TextFormField(
              controller: _reasonCtrl,
              decoration: InputDecoration(
                labelText: 'Reason',
                hintText: 'e.g. Friendly staff, punctual...',
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.input),
                  borderSide: const BorderSide(color: AppColors.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.input),
                  borderSide: const BorderSide(color: AppColors.line),
                ),
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Please enter a reason'
                  : null,
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _commentCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Tell us more',
                hintText: 'Share details about your experience...',
                filled: true,
                fillColor: AppColors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.input),
                  borderSide: const BorderSide(color: AppColors.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.input),
                  borderSide: const BorderSide(color: AppColors.line),
                ),
              ),
              validator: (v) => (v == null || v.trim().length < 5)
                  ? 'Please write at least 5 characters'
                  : null,
            ),
            const SizedBox(height: 24),

            PrimaryButton(
              label: AppStrings.submitFeedback,
              trailingIcon: Icons.arrow_forward,
              loading: _submitting,
              onPressed: canSubmit ? _submit : null,
            ),
          ],
        ),
      ),
    );
  }
}
