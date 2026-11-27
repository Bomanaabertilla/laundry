import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_store.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../../core/theme.dart';

class AvailabilityScreen extends StatelessWidget {
  const AvailabilityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final days = store.currentProvider!.availability
      ..sort((a, b) => a.date.compareTo(b.date));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Availability'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _pickDate(context, store),
          ),
        ],
      ),
      body: days.isEmpty
          ? EmptyState(
              icon: Icons.calendar_month_outlined,
              message: 'No availability set.\nAdd a day to get started.',
              actionLabel: 'Add Day',
              onAction: () => _pickDate(context, store),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: days.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _DayCard(day: days[i], store: store),
            ),
    );
  }

  Future<void> _pickDate(BuildContext context, AppStore store) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (picked == null) return;
    final exists = store.currentProvider!.availability
        .any((d) => _sameDay(d.date, picked));
    if (exists) {
      if (context.mounted) {
        showSnack(context, 'That date already exists.', error: true);
      }
      return;
    }
    store.addAvailabilityDay(picked);
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _DayCard extends StatelessWidget {
  final AvailabilityDay day;
  final AppStore store;
  const _DayCard({required this.day, required this.store});

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      DateFormat('EEEE, d MMMM yyyy').format(day.date),
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ),
                  StatusBadge(
                    label: day.isPublished ? 'Published' : 'Draft',
                    color: day.isPublished
                        ? AppTheme.success
                        : AppTheme.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...day.slots.map((slot) => _SlotRow(
                    slot: slot,
                    dayId: day.id,
                    store: store,
                    onEdit: _showSlotForm,
                  )),
              const SizedBox(height: 8),
              Row(
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Slot'),
                    onPressed: () => _showSlotForm(context, day.id),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      try {
                        if (day.isPublished) {
                          store.unpublishDay(day.id);
                        } else {
                          store.publishDay(day.id);
                        }
                      } catch (e) {
                        showSnack(context, e.toString(), error: true);
                      }
                    },
                    child: Text(day.isPublished ? 'Unpublish' : 'Publish'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  void _showSlotForm(BuildContext context, String dayId,
      {TimeSlot? slot}) {
    final startCtrl =
        TextEditingController(text: slot?.startTime ?? '09:00');
    final endCtrl =
        TextEditingController(text: slot?.endTime ?? '10:00');
    final capCtrl = TextEditingController(
        text: slot != null ? slot.capacity.toString() : '');
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(slot == null ? 'Add Time Slot' : 'Edit Slot',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _timeField(ctx, startCtrl, 'Start Time'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _timeField(ctx, endCtrl, 'End Time'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: capCtrl,
                decoration:
                    const InputDecoration(labelText: 'Max Capacity'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Required';
                  final n = int.tryParse(v);
                  if (n == null || n < 1) return 'Must be ≥ 1';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  if (slot == null) {
                    store.addSlot(dayId, startCtrl.text, endCtrl.text,
                        int.parse(capCtrl.text));
                  } else {
                    store.updateSlot(dayId, slot.id, startCtrl.text,
                        endCtrl.text, int.parse(capCtrl.text));
                  }
                  Navigator.pop(ctx);
                },
                child: Text(slot == null ? 'Add' : 'Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _timeField(
      BuildContext context, TextEditingController ctrl, String label) =>
      TextFormField(
        controller: ctrl,
        decoration: InputDecoration(labelText: label),
        readOnly: true,
        onTap: () async {
          final parts = ctrl.text.split(':');
          final picked = await showTimePicker(
            context: context,
            initialTime: TimeOfDay(
                hour: int.parse(parts[0]), minute: int.parse(parts[1])),
          );
          if (picked != null) {
            ctrl.text =
                '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
          }
        },
        validator: (v) =>
            v == null || v.isEmpty ? 'Required' : null,
      );
}

class _SlotRow extends StatelessWidget {
  final TimeSlot slot;
  final String dayId;
  final AppStore store;
  final void Function(BuildContext context, String dayId, {TimeSlot? slot}) onEdit;
  const _SlotRow(
      {required this.slot,
      required this.dayId,
      required this.store,
      required this.onEdit});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            Text('${slot.startTime} – ${slot.endTime}',
                style: const TextStyle(
                    fontWeight: FontWeight.w500, fontSize: 13)),
            const SizedBox(width: 8),
            Text('Cap: ${slot.capacity}  •  Booked: ${slot.bookedCount}',
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 12)),
            const Spacer(),
            GestureDetector(
              onTap: () => onEdit(context, dayId, slot: slot),
              child: const Icon(Icons.edit_outlined,
                  size: 16, color: AppTheme.textSecondary),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () async {
                final ok = await confirmDialog(context,
                    title: 'Remove Slot',
                    message: 'Remove this time slot?');
                if (!ok) return;
                try {
                  store.removeSlot(dayId, slot.id);
                } catch (e) {
                  if (context.mounted) {
                    showSnack(context, e.toString(), error: true);
                  }
                }
              },
              child: const Icon(Icons.delete_outline,
                  size: 16, color: AppTheme.danger),
            ),
          ],
        ),
      );
}
