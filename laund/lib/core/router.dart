import 'package:go_router/go_router.dart';
import '../providers/app_store.dart';
import '../screens/customer/customer_home.dart';
import '../screens/customer/provider_detail.dart';
import '../screens/customer/booking_form.dart';
import '../screens/owner/owner_auth.dart';
import '../screens/owner/owner_dashboard.dart';
import '../screens/owner/owner_profile.dart';
import '../screens/owner/categories_screen.dart';
import '../screens/owner/services_screen.dart';
import '../screens/owner/availability_screen.dart';
import '../screens/owner/bookings_screen.dart';
import '../screens/owner/sales_screen.dart';
import '../screens/owner/expenses_screen.dart';
import '../models/models.dart';

GoRouter buildRouter(AppStore store) => GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        final ownerPaths = [
          '/owner/dashboard',
          '/owner/profile',
          '/owner/categories',
          '/owner/services',
          '/owner/availability',
          '/owner/bookings',
          '/owner/sales',
          '/owner/expenses',
        ];
        if (ownerPaths.contains(state.matchedLocation) &&
            !store.isOwnerLoggedIn) {
          return '/owner/login';
        }
        return null;
      },
      routes: [
        GoRoute(path: '/', builder: (_, __) => const CustomerHomeScreen()),
        GoRoute(
          path: '/provider/:id',
          builder: (_, state) =>
              ProviderDetailScreen(providerId: state.pathParameters['id']!),
        ),
        GoRoute(
          path: '/book',
          builder: (_, state) =>
              BookingFormScreen(extra: state.extra as Map<String, dynamic>),
        ),
        GoRoute(
          path: '/booking-confirmation',
          builder: (_, state) =>
              BookingConfirmationScreen(booking: state.extra as Booking),
        ),
        GoRoute(
            path: '/owner/login',
            builder: (_, __) => const OwnerLoginScreen()),
        GoRoute(
            path: '/owner/register',
            builder: (_, __) => const OwnerRegisterScreen()),
        GoRoute(
            path: '/owner/dashboard',
            builder: (_, __) => const OwnerDashboard()),
        GoRoute(
            path: '/owner/profile',
            builder: (_, __) => const OwnerProfileScreen()),
        GoRoute(
            path: '/owner/categories',
            builder: (_, __) => const CategoriesScreen()),
        GoRoute(
            path: '/owner/services',
            builder: (_, __) => const ServicesScreen()),
        GoRoute(
            path: '/owner/availability',
            builder: (_, __) => const AvailabilityScreen()),
        GoRoute(
            path: '/owner/bookings',
            builder: (_, __) => const BookingsScreen()),
        GoRoute(
            path: '/owner/sales', builder: (_, __) => const SalesScreen()),
        GoRoute(
            path: '/owner/expenses',
            builder: (_, __) => const ExpensesScreen()),
      ],
    );
