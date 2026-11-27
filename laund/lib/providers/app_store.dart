import 'dart:convert';
import 'package:flutter/foundation.dart' hide Category;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';

const _uuid = Uuid();

class AppStore extends ChangeNotifier {
  List<LaundryProvider> _providers = [];
  LaundryProvider? _currentProvider; // logged-in owner
  bool _isLoaded = false;

  List<LaundryProvider> get providers => _providers;
  LaundryProvider? get currentProvider => _currentProvider;
  bool get isLoaded => _isLoaded;
  bool get isOwnerLoggedIn => _currentProvider != null;

  // ── Persistence ─────────────────────────────────────────────────────────────

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('providers');
    if (raw != null) {
      final list = jsonDecode(raw) as List;
      _providers = list.map((j) => LaundryProvider.fromJson(j)).toList();
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'providers', jsonEncode(_providers.map((p) => p.toJson()).toList()));
  }

  void _notify() {
    notifyListeners();
    _save();
  }

  // ── Auth ─────────────────────────────────────────────────────────────────────

  bool loginOwner(String providerId, String pin) {
    final p = _providers.where((p) => p.id == providerId).firstOrNull;
    if (p != null && p.pin == pin) {
      _currentProvider = p;
      notifyListeners();
      return true;
    }
    return false;
  }

  void logoutOwner() {
    _currentProvider = null;
    notifyListeners();
  }

  // ── Provider Registration ────────────────────────────────────────────────────

  LaundryProvider registerProvider({
    required String name,
    required String phone,
    required String address,
    String? description,
    required String pin,
  }) {
    final p = LaundryProvider(
      id: _uuid.v4(),
      name: name,
      phone: phone,
      address: address,
      description: description,
      pin: pin,
      isProfileComplete: true,
    );
    _providers.add(p);
    _currentProvider = p;
    _notify();
    return p;
  }

  void updateProviderProfile({
    required String name,
    required String phone,
    required String address,
    String? description,
  }) {
    final p = _currentProvider!;
    p.name = name;
    p.phone = phone;
    p.address = address;
    p.description = description;
    p.isProfileComplete = true;
    _notify();
  }

  // ── Categories ───────────────────────────────────────────────────────────────

  void addCategory(String name) {
    final p = _currentProvider!;
    if (p.categories.any((c) => c.name.toLowerCase() == name.toLowerCase())) {
      throw Exception('Category "$name" already exists.');
    }
    p.categories.add(Category(id: _uuid.v4(), name: name));
    _notify();
  }

  void updateCategory(String id, String name) {
    final p = _currentProvider!;
    final c = p.categories.firstWhere((c) => c.id == id);
    if (p.categories
        .any((c) => c.id != id && c.name.toLowerCase() == name.toLowerCase())) {
      throw Exception('Category "$name" already exists.');
    }
    c.name = name;
    _notify();
  }

  void toggleCategory(String id) {
    final c = _currentProvider!.categories.firstWhere((c) => c.id == id);
    c.isActive = !c.isActive;
    _notify();
  }

  void deleteCategory(String id) {
    final p = _currentProvider!;
    final inUse = p.services.any((s) => s.categoryId == id);
    if (inUse) throw Exception('Category is in use by a service.');
    p.categories.removeWhere((c) => c.id == id);
    _notify();
  }

  // ── Services ─────────────────────────────────────────────────────────────────

  void addService({
    required String name,
    required double price,
    String? categoryId,
  }) {
    _currentProvider!.services.add(LaundryService(
      id: _uuid.v4(),
      name: name,
      price: price,
      categoryId: categoryId,
    ));
    _notify();
  }

  void updateService(
      String id, String name, double price, String? categoryId) {
    final s =
        _currentProvider!.services.firstWhere((s) => s.id == id);
    s.name = name;
    s.price = price;
    s.categoryId = categoryId;
    _notify();
  }

  void toggleService(String id) {
    final s =
        _currentProvider!.services.firstWhere((s) => s.id == id);
    s.isActive = !s.isActive;
    _notify();
  }

  // ── Availability ─────────────────────────────────────────────────────────────

  AvailabilityDay addAvailabilityDay(DateTime date) {
    final p = _currentProvider!;
    final day = AvailabilityDay(id: _uuid.v4(), date: date, slots: []);
    p.availability.add(day);
    _notify();
    return day;
  }

  void addSlot(String dayId, String start, String end, int capacity) {
    final day = _currentProvider!.availability.firstWhere((d) => d.id == dayId);
    day.slots.add(TimeSlot(
      id: _uuid.v4(),
      startTime: start,
      endTime: end,
      capacity: capacity,
    ));
    _notify();
  }

  void updateSlot(
      String dayId, String slotId, String start, String end, int capacity) {
    final slot = _currentProvider!.availability
        .firstWhere((d) => d.id == dayId)
        .slots
        .firstWhere((s) => s.id == slotId);
    slot.startTime = start;
    slot.endTime = end;
    slot.capacity = capacity;
    _notify();
  }

  void removeSlot(String dayId, String slotId) {
    final p = _currentProvider!;
    final hasBooking = p.bookings.any((b) =>
        b.availabilityDayId == dayId &&
        b.slotId == slotId &&
        b.status != BookingStatus.cancelled);
    if (hasBooking) throw Exception('Slot has active bookings.');
    final day = p.availability.firstWhere((d) => d.id == dayId);
    day.slots.removeWhere((s) => s.id == slotId);
    if (day.slots.isEmpty) p.availability.removeWhere((d) => d.id == dayId);
    _notify();
  }

  void publishDay(String dayId) {
    final day =
        _currentProvider!.availability.firstWhere((d) => d.id == dayId);
    if (day.slots.isEmpty) throw Exception('Add at least one slot first.');
    day.isPublished = true;
    _notify();
  }

  void unpublishDay(String dayId) {
    final day =
        _currentProvider!.availability.firstWhere((d) => d.id == dayId);
    day.isPublished = false;
    _notify();
  }

  // ── Customer Booking ─────────────────────────────────────────────────────────

  Booking createBooking({
    required String providerId,
    required String serviceId,
    required String availabilityDayId,
    required String slotId,
    required DateTime bookingDate,
    required String slotStartTime,
    required String slotEndTime,
    required String customerName,
    required String customerPhone,
    String? notes,
  }) {
    final provider = _providers.firstWhere((p) => p.id == providerId);
    final day =
        provider.availability.firstWhere((d) => d.id == availabilityDayId);
    final slot = day.slots.firstWhere((s) => s.id == slotId);

    if (slot.isFull) throw Exception('This slot is fully booked.');

    final booking = Booking(
      id: _uuid.v4(),
      reference: 'LND-${_uuid.v4().substring(0, 6).toUpperCase()}',
      providerId: providerId,
      serviceId: serviceId,
      availabilityDayId: availabilityDayId,
      slotId: slotId,
      bookingDate: bookingDate,
      slotStartTime: slotStartTime,
      slotEndTime: slotEndTime,
      customerName: customerName,
      customerPhone: customerPhone,
      notes: notes,
      createdAt: DateTime.now(),
    );

    slot.bookedCount++;
    provider.bookings.add(booking);
    _notify();
    return booking;
  }

  void updateBookingStatus(String bookingId, BookingStatus status) {
    final p = _currentProvider!;
    final b = p.bookings.firstWhere((b) => b.id == bookingId);
    b.status = status;
    _notify();
  }

  // ── Sales ────────────────────────────────────────────────────────────────────

  Sale addSale({
    required String customerName,
    required String customerPhone,
    required List<SaleItem> items,
    String? bookingId,
    String? notes,
  }) {
    final sale = Sale(
      id: _uuid.v4(),
      reference: 'SL-${_uuid.v4().substring(0, 6).toUpperCase()}',
      providerId: _currentProvider!.id,
      customerName: customerName,
      customerPhone: customerPhone,
      items: items,
      bookingId: bookingId,
      notes: notes,
      createdAt: DateTime.now(),
    );
    _currentProvider!.sales.add(sale);
    _notify();
    return sale;
  }

  void updateSaleStatus(String saleId, SaleStatus status) {
    final s = _currentProvider!.sales.firstWhere((s) => s.id == saleId);
    s.status = status;
    _notify();
  }

  void updatePaymentStatus(String saleId, PaymentStatus status) {
    final s = _currentProvider!.sales.firstWhere((s) => s.id == saleId);
    s.paymentStatus = status;
    _notify();
  }

  // ── Expenses ─────────────────────────────────────────────────────────────────

  void addExpense({
    required String description,
    required double amount,
    required String category,
    required DateTime date,
    required String paymentMethod,
    String? notes,
  }) {
    _currentProvider!.expenses.add(Expense(
      id: _uuid.v4(),
      providerId: _currentProvider!.id,
      description: description,
      amount: amount,
      category: category,
      date: date,
      paymentMethod: paymentMethod,
      notes: notes,
      createdAt: DateTime.now(),
    ));
    _notify();
  }

  void updateExpense(
    String id, {
    required String description,
    required double amount,
    required String category,
    required DateTime date,
    required String paymentMethod,
    String? notes,
  }) {
    final e = _currentProvider!.expenses.firstWhere((e) => e.id == id);
    e.description = description;
    e.amount = amount;
    e.category = category;
    e.date = date;
    e.paymentMethod = paymentMethod;
    e.notes = notes;
    _notify();
  }

  void deleteExpense(String id) {
    _currentProvider!.expenses.removeWhere((e) => e.id == id);
    _notify();
  }
}
