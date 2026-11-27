import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_store.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../../core/theme.dart';

class BookingFormScreen extends StatefulWidget {
  final Map<String, dynamic> extra;
  const BookingFormScreen({super.key, required this.extra});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final store = context.read<AppStore>();
      final day = widget.extra['day'] as AvailabilityDay;
      final slot = widget.extra['slot'] as TimeSlot;
      final booking = store.createBooking(
        providerId: widget.extra['providerId'],
        serviceId: (widget.extra['service'] as LaundryService).id,
        availabilityDayId: day.id,
        slotId: slot.id,
        bookingDate: day.date,
        slotStartTime: slot.startTime,
        slotEndTime: slot.endTime,
        customerName: _nameCtrl.text.trim(),
        customerPhone: _phoneCtrl.text.trim(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      if (mounted) {
        context.pushReplacement('/booking-confirmation', extra: booking);
      }
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.extra['service'] as LaundryService;
    final day = widget.extra['day'] as AvailabilityDay;
    final slot = widget.extra['slot'] as TimeSlot;

    return Scaffold(
      appBar: AppBar(title: const Text('Book Service')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Summary card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Booking Summary',
                        style: TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15)),
                    const Divider(height: 20),
                    InfoRow(label: 'Service', value: service.name),
                    InfoRow(label: 'Price', value: formatAmount(service.price)),
                    InfoRow(
                        label: 'Date',
                        value: DateFormat('EEE, d MMM yyyy').format(day.date)),
                    InfoRow(
                        label: 'Time',
                        value: '${slot.startTime} – ${slot.endTime}'),
                  ],
                ),
              ),
            ),

            const SectionHeader(title: 'YOUR DETAILS'),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
              textCapitalization: TextCapitalization.words,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneCtrl,
              decoration: const InputDecoration(labelText: 'Phone Number'),
              keyboardType: TextInputType.phone,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Phone is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Any special instructions…'),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Confirm Booking'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ── Booking Confirmation ──────────────────────────────────────────────────────

class BookingConfirmationScreen extends StatelessWidget {
  final Booking booking;
  const BookingConfirmationScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final store = context.read<AppStore>();
    final provider =
        store.providers.firstWhere((p) => p.id == booking.providerId);
    final service =
        provider.services.firstWhere((s) => s.id == booking.serviceId);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppTheme.success.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    color: AppTheme.success, size: 40),
              ),
              const SizedBox(height: 20),
              const Text('Booking Confirmed!',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('Your booking reference is',
                  style: TextStyle(
                      color: AppTheme.textSecondary, fontSize: 14)),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(booking.reference,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primary,
                        letterSpacing: 2)),
              ),
              const SizedBox(height: 28),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      InfoRow(label: 'Provider', value: provider.name),
                      InfoRow(label: 'Service', value: service.name),
                      InfoRow(
                          label: 'Date',
                          value: DateFormat('EEE, d MMM yyyy')
                              .format(booking.bookingDate)),
                      InfoRow(
                          label: 'Time',
                          value:
                              '${booking.slotStartTime} – ${booking.slotEndTime}'),
                      InfoRow(label: 'Name', value: booking.customerName),
                      InfoRow(label: 'Phone', value: booking.customerPhone),
                      if (booking.notes != null)
                        InfoRow(label: 'Notes', value: booking.notes!),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Back to Home'),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
