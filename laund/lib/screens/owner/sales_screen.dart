import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_store.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../../core/theme.dart';

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  SaleStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final p = store.currentProvider!;
    var sales = p.sales.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (_filter != null) {
      sales = sales.where((s) => s.status == _filter).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddSale(context, store),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _chip('All', null),
                ...SaleStatus.values.map((s) => _chip(s.label, s)),
              ],
            ),
          ),
          Expanded(
            child: sales.isEmpty
                ? EmptyState(
                    icon: Icons.point_of_sale_outlined,
                    message: 'No sales recorded.',
                    actionLabel: 'Add Sale',
                    onAction: () => _showAddSale(context, store),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: sales.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final s = sales[i];
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _showDetail(context, store, s),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(s.reference,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13,
                                              color: AppTheme.primary)),
                                    ),
                                    StatusBadge(
                                        label: s.paymentStatus.label,
                                        color: _payColor(s.paymentStatus)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(s.customerName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15)),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    StatusBadge(
                                        label: s.status.label,
                                        color: _saleColor(s.status)),
                                    const Spacer(),
                                    Text(formatAmount(s.total),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 15)),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                    DateFormat('d MMM yyyy, HH:mm')
                                        .format(s.createdAt),
                                    style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 12)),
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

  Widget _chip(String label, SaleStatus? status) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: FilterChip(
          label: Text(label),
          selected: _filter == status,
          onSelected: (_) => setState(() => _filter = status),
        ),
      );

  void _showDetail(BuildContext context, AppStore store, Sale sale) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(sale.reference,
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          color: AppTheme.primary)),
                ),
                StatusBadge(
                    label: sale.status.label,
                    color: _saleColor(sale.status)),
              ],
            ),
            const Divider(height: 24),
            InfoRow(label: 'Customer', value: sale.customerName),
            InfoRow(label: 'Phone', value: sale.customerPhone),
            InfoRow(
                label: 'Date',
                value: DateFormat('d MMM yyyy').format(sale.createdAt)),
            const SectionHeader(title: 'ITEMS'),
            ...sale.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                          child: Text(
                              '${item.serviceName} × ${item.quantity}')),
                      Text(formatAmount(item.total),
                          style: const TextStyle(
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                )),
            const Divider(height: 16),
            Row(
              children: [
                const Text('Total',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text(formatAmount(sale.total),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: AppTheme.primary)),
              ],
            ),
            const SectionHeader(title: 'UPDATE ORDER STATUS'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SaleStatus.values.map((s) {
                final sel = sale.status == s;
                return GestureDetector(
                  onTap: () {
                    store.updateSaleStatus(sale.id, s);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel
                          ? _saleColor(s).withOpacity(0.12)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: sel ? _saleColor(s) : AppTheme.border),
                    ),
                    child: Text(s.label,
                        style: TextStyle(
                            color: sel
                                ? _saleColor(s)
                                : AppTheme.textSecondary,
                            fontWeight: sel
                                ? FontWeight.w600
                                : FontWeight.normal,
                            fontSize: 13)),
                  ),
                );
              }).toList(),
            ),
            const SectionHeader(title: 'PAYMENT STATUS'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: PaymentStatus.values.map((s) {
                final sel = sale.paymentStatus == s;
                return GestureDetector(
                  onTap: () {
                    store.updatePaymentStatus(sale.id, s);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel
                          ? _payColor(s).withOpacity(0.12)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: sel ? _payColor(s) : AppTheme.border),
                    ),
                    child: Text(s.label,
                        style: TextStyle(
                            color: sel
                                ? _payColor(s)
                                : AppTheme.textSecondary,
                            fontWeight: sel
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

  void _showAddSale(BuildContext context, AppStore store) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final services =
        store.currentProvider!.services.where((s) => s.isActive).toList();
    final Map<String, int> quantities = {};

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          builder: (_, ctrl) => Form(
            key: formKey,
            child: ListView(
              controller: ctrl,
              padding: EdgeInsets.fromLTRB(
                  24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
              children: [
                const Text('New Sale',
                    style: TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Customer Name'),
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Required'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Phone Number'),
                  keyboardType: TextInputType.phone,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Required'
                      : null,
                ),
                const SectionHeader(title: 'ITEMS'),
                if (services.isEmpty)
                  const Text('No active services.',
                      style: TextStyle(color: AppTheme.textSecondary))
                else
                  ...services.map((s) {
                    final qty = quantities[s.id] ?? 0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                              child: Text(s.name,
                                  style: const TextStyle(fontSize: 14))),
                          Text(formatAmount(s.price),
                              style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 13)),
                          const SizedBox(width: 12),
                          _qtyBtn(Icons.remove, () {
                            if (qty > 0) {
                              setModal(() => quantities[s.id] = qty - 1);
                            }
                          }),
                          SizedBox(
                            width: 32,
                            child: Text('$qty',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                          ),
                          _qtyBtn(Icons.add, () {
                            setModal(() => quantities[s.id] = qty + 1);
                          }),
                        ],
                      ),
                    );
                  }),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Notes (optional)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    final items = services
                        .where((s) => (quantities[s.id] ?? 0) > 0)
                        .map((s) => SaleItem(
                              serviceId: s.id,
                              serviceName: s.name,
                              unitPrice: s.price,
                              quantity: quantities[s.id]!,
                            ))
                        .toList();
                    if (items.isEmpty) {
                      showSnack(context, 'Add at least one item.',
                          error: true);
                      return;
                    }
                    store.addSale(
                      customerName: nameCtrl.text.trim(),
                      customerPhone: phoneCtrl.text.trim(),
                      items: items,
                      notes: notesCtrl.text.trim().isEmpty
                          ? null
                          : notesCtrl.text.trim(),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text('Record Sale'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.border),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 16),
        ),
      );

  Color _saleColor(SaleStatus s) => switch (s) {
        SaleStatus.received => AppTheme.warning,
        SaleStatus.processing => const Color(0xFF8B5CF6),
        SaleStatus.ready => AppTheme.primary,
        SaleStatus.completed => AppTheme.success,
        SaleStatus.cancelled => AppTheme.danger,
      };

  Color _payColor(PaymentStatus s) => switch (s) {
        PaymentStatus.pending => AppTheme.warning,
        PaymentStatus.partial => const Color(0xFF8B5CF6),
        PaymentStatus.completed => AppTheme.success,
      };
}
