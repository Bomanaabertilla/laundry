import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_store.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../../core/theme.dart';

class ProviderDetailScreen extends StatefulWidget {
  final String providerId;
  const ProviderDetailScreen({super.key, required this.providerId});

  @override
  State<ProviderDetailScreen> createState() => _ProviderDetailScreenState();
}

class _ProviderDetailScreenState extends State<ProviderDetailScreen> {
  LaundryService? _selectedService;
  AvailabilityDay? _selectedDay;
  TimeSlot? _selectedSlot;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final provider =
        store.providers.firstWhere((p) => p.id == widget.providerId);
    final services = provider.services.where((s) => s.isActive).toList();
    final days = provider.availability
        .where((d) => d.isPublished && d.date.isAfter(DateTime.now().subtract(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return Scaffold(
      appBar: AppBar(title: Text(provider.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Provider info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (provider.description != null) ...[
                    Text(provider.description!,
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 14)),
                    const SizedBox(height: 10),
                  ],
                  Row(children: [
                    const Icon(Icons.location_on_outlined,
                        size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(provider.address,
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13)),
                  ]),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.phone_outlined,
                        size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 4),
                    Text(provider.phone,
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 13)),
                  ]),
                ],
              ),
            ),
          ),

          // Services
          const SectionHeader(title: 'SELECT SERVICE'),
          if (services.isEmpty)
            const Text('No services available.',
                style: TextStyle(color: AppTheme.textSecondary))
          else
            ...services.map((s) => _ServiceTile(
                  service: s,
                  selected: _selectedService?.id == s.id,
                  onTap: () => setState(() {
                    _selectedService = s;
                    _selectedSlot = null;
                  }),
                )),

          // Availability
          const SectionHeader(title: 'SELECT DATE'),
          if (days.isEmpty)
            const Text('No availability published.',
                style: TextStyle(color: AppTheme.textSecondary))
          else
            SizedBox(
              height: 72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: days.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final d = days[i];
                  final selected = _selectedDay?.id == d.id;
                  return GestureDetector(
                    onTap: () => setState(() {
                      _selectedDay = d;
                      _selectedSlot = null;
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 60,
                      decoration: BoxDecoration(
                        color: selected ? AppTheme.primary : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: selected
                                ? AppTheme.primary
                                : AppTheme.border),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(DateFormat('EEE').format(d.date),
                              style: TextStyle(
                                  fontSize: 11,
                                  color: selected
                                      ? Colors.white70
                                      : AppTheme.textSecondary)),
                          Text(DateFormat('d').format(d.date),
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? Colors.white
                                      : AppTheme.textPrimary)),
                          Text(DateFormat('MMM').format(d.date),
                              style: TextStyle(
                                  fontSize: 11,
                                  color: selected
                                      ? Colors.white70
                                      : AppTheme.textSecondary)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

          // Time slots
          if (_selectedDay != null) ...[
            const SectionHeader(title: 'SELECT TIME SLOT'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _selectedDay!.slots.map((slot) {
                final full = slot.isFull;
                final selected = _selectedSlot?.id == slot.id;
                return GestureDetector(
                  onTap: full ? null : () => setState(() => _selectedSlot = slot),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: full
                          ? const Color(0xFFF1F3F5)
                          : selected
                              ? AppTheme.primary
                              : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: full
                              ? AppTheme.border
                              : selected
                                  ? AppTheme.primary
                                  : AppTheme.border),
                    ),
                    child: Column(
                      children: [
                        Text('${slot.startTime} – ${slot.endTime}',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: full
                                    ? AppTheme.textSecondary
                                    : selected
                                        ? Colors.white
                                        : AppTheme.textPrimary)),
                        Text(
                            full
                                ? 'Full'
                                : '${slot.available} left',
                            style: TextStyle(
                                fontSize: 11,
                                color: full
                                    ? AppTheme.textSecondary
                                    : selected
                                        ? Colors.white70
                                        : AppTheme.textSecondary)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],

          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: (_selectedService != null &&
                    _selectedDay != null &&
                    _selectedSlot != null)
                ? () => context.push('/book', extra: {
                      'providerId': provider.id,
                      'service': _selectedService,
                      'day': _selectedDay,
                      'slot': _selectedSlot,
                    })
                : null,
            child: const Text('Continue to Book'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final LaundryService service;
  final bool selected;
  final VoidCallback onTap;
  const _ServiceTile(
      {required this.service, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppTheme.primary.withOpacity(0.06) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: selected ? AppTheme.primary : AppTheme.border,
                width: selected ? 1.5 : 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(service.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w500, fontSize: 14)),
              ),
              Text(formatAmount(service.price),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: AppTheme.primary)),
              const SizedBox(width: 8),
              Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: selected ? AppTheme.primary : AppTheme.textSecondary,
                  size: 20),
            ],
          ),
        ),
      );
}
