import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/app_store.dart';
import '../../models/models.dart';
import '../../widgets/common.dart';
import '../../core/theme.dart';

class OwnerDashboard extends StatelessWidget {
  const OwnerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final p = store.currentProvider!;

    final upcomingBookings = p.bookings
        .where((b) =>
            b.status != BookingStatus.completed &&
            b.status != BookingStatus.cancelled)
        .length;
    final todaySales = p.sales
        .where((s) {
          final now = DateTime.now();
          return s.createdAt.year == now.year &&
              s.createdAt.month == now.month &&
              s.createdAt.day == now.day;
        })
        .fold(0.0, (sum, s) => sum + s.total);
    final monthExpenses = p.expenses
        .where((e) {
          final now = DateTime.now();
          return e.date.year == now.year && e.date.month == now.month;
        })
        .fold(0.0, (sum, e) => sum + e.amount);

    return Scaffold(
      appBar: AppBar(
        title: Text(p.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            onPressed: () {
              store.logoutOwner();
              context.go('/');
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Stats row
          Row(
            children: [
              _StatCard(
                label: 'Upcoming',
                value: '$upcomingBookings',
                sub: 'bookings',
                icon: Icons.calendar_today_outlined,
                color: AppTheme.primary,
              ),
              const SizedBox(width: 10),
              _StatCard(
                label: "Today's Sales",
                value: formatAmount(todaySales),
                sub: 'revenue',
                icon: Icons.trending_up_outlined,
                color: AppTheme.success,
              ),
              const SizedBox(width: 10),
              _StatCard(
                label: 'This Month',
                value: formatAmount(monthExpenses),
                sub: 'expenses',
                icon: Icons.receipt_long_outlined,
                color: AppTheme.warning,
              ),
            ],
          ),

          const SectionHeader(title: 'MANAGE'),
          _NavTile(
            icon: Icons.store_outlined,
            title: 'Business Profile',
            subtitle: 'Edit your business info',
            onTap: () => context.push('/owner/profile'),
          ),
          _NavTile(
            icon: Icons.category_outlined,
            title: 'Categories',
            subtitle: '${p.categories.length} categories',
            onTap: () => context.push('/owner/categories'),
          ),
          _NavTile(
            icon: Icons.local_laundry_service_outlined,
            title: 'Services & Pricing',
            subtitle: '${p.services.length} services',
            onTap: () => context.push('/owner/services'),
          ),
          _NavTile(
            icon: Icons.calendar_month_outlined,
            title: 'Availability',
            subtitle: '${p.availability.where((d) => d.isPublished).length} days published',
            onTap: () => context.push('/owner/availability'),
          ),
          _NavTile(
            icon: Icons.book_online_outlined,
            title: 'Bookings',
            subtitle: '$upcomingBookings active',
            onTap: () => context.push('/owner/bookings'),
          ),
          _NavTile(
            icon: Icons.point_of_sale_outlined,
            title: 'Sales',
            subtitle: '${p.sales.length} total',
            onTap: () => context.push('/owner/sales'),
          ),
          _NavTile(
            icon: Icons.receipt_long_outlined,
            title: 'Expenses',
            subtitle: '${p.expenses.length} recorded',
            onTap: () => context.push('/owner/expenses'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String sub;
  final IconData icon;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.sub,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(height: 8),
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              Text(sub,
                  style: const TextStyle(
                      color: AppTheme.textSecondary, fontSize: 11)),
            ],
          ),
        ),
      );
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _NavTile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap});

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 20),
          ),
          title: Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.w500, fontSize: 14)),
          subtitle: Text(subtitle,
              style: const TextStyle(
                  color: AppTheme.textSecondary, fontSize: 12)),
          trailing: const Icon(Icons.chevron_right,
              color: AppTheme.textSecondary, size: 20),
          onTap: onTap,
        ),
      );
}
