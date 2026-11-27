import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_store.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../../core/theme.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  BookingStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final p = store.currentProvider!;
    var bookings = p.bookings.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (_filter != null) {
      bookings = bookings.where((b) => b.status == _filter).toList();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Bookings')),
      body: Column(
        children: [
          // Filter chips
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _chip('All', null),
                ...BookingStatus.values.map((s) => _chip(s.label, s)),
              ],
            ),
          ),
          Expanded(
            child: bookings.isEmpty
                ? const EmptyState(
                    icon: Icons.book_online_outlined,
                    message: 'No bookings found.')
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: bookings.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final b = bookings[i];
                      final service = p.services
                          .where((s) => s.id == b.serviceId)
                          .firstOrNull;
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _showDetail(context, store, b),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(b.reference,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
                                              color: AppTheme.primary)),
                                    ),
                                    StatusBadge(
                                        label: b.status.label,
                                        color: _statusColor(b.status)),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(b.customerName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15)),
                                const SizedBox(height: 2),
                                Text(
                                    '${service?.name ?? 'Unknown'} • ${DateFormat('d MMM').format(b.bookingDate)} ${b.slotStartTime}',
                                    style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 13)),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, BookingStatus? status) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: FilterChip(
          label: Text(label),
          selected: _filter == status,
          onSelected: (_) => setState(() => _filter = status),
        ),
      );

  void _showDetail(BuildContext context, AppStore store, Booking b) {
    final p = store.currentProvider!;
    final service =
        p.services.where((s) => s.id == b.serviceId).firstOrNull;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(b.reference,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppTheme.primary)),
                ),
                StatusBadge(
                    label: b.status.label,
                    color: _statusColor(b.status)),
              ],
            ),
            const Divider(height: 24),
            InfoRow(label: 'Customer', value: b.customerName),
            InfoRow(label: 'Phone', value: b.customerPhone),
            InfoRow(label: 'Service', value: service?.name ?? '—'),
            InfoRow(
                label: 'Date',
                value: DateFormat('EEE, d MMM yyyy').format(b.bookingDate)),
            InfoRow(
                label: 'Time',
                value: '${b.slotStartTime} – ${b.slotEndTime}'),
            if (b.notes != null) InfoRow(label: 'Notes', value: b.notes!),
            const SectionHeader(title: 'UPDATE STATUS'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: BookingStatus.values.map((s) {
                final selected = b.status == s;
                return GestureDetector(
                  onTap: () {
                    store.updateBookingStatus(b.id, s);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? _statusColor(s).withOpacity(0.12)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: selected
                              ? _statusColor(s)
                              : AppTheme.border),
                    ),
                    child: Text(s.label,
                        style: TextStyle(
                            color: selected
                                ? _statusColor(s)
                                : AppTheme.textSecondary,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.normal,
                            fontSize: 13)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Color _statusColor(BookingStatus s) => switch (s) {
        BookingStatus.pending => AppTheme.warning,
        BookingStatus.confirmed => AppTheme.primary,
        BookingStatus.processing => const Color(0xFF8B5CF6),
        BookingStatus.ready => AppTheme.success,
        BookingStatus.completed => AppTheme.textSecondary,
        BookingStatus.cancelled => AppTheme.danger,
      };
}
