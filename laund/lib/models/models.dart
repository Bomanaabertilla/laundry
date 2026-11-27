
// ── Category ──────────────────────────────────────────────────────────────────

class Category {
  final String id;
  String name;
  bool isActive;

  Category({required this.id, required this.name, this.isActive = true});

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'isActive': isActive};

  factory Category.fromJson(Map<String, dynamic> j) =>
      Category(id: j['id'], name: j['name'], isActive: j['isActive'] ?? true);
}

// ── Service ───────────────────────────────────────────────────────────────────

class LaundryService {
  final String id;
  String name;
  double price;
  String? categoryId;
  bool isActive;

  LaundryService({
    required this.id,
    required this.name,
    required this.price,
    this.categoryId,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'categoryId': categoryId,
        'isActive': isActive,
      };

  factory LaundryService.fromJson(Map<String, dynamic> j) => LaundryService(
        id: j['id'],
        name: j['name'],
        price: (j['price'] as num).toDouble(),
        categoryId: j['categoryId'],
        isActive: j['isActive'] ?? true,
      );
}

// ── Time Slot ─────────────────────────────────────────────────────────────────

class TimeSlot {
  final String id;
  String startTime; // "09:00"
  String endTime;   // "10:00"
  int capacity;
  int bookedCount;

  TimeSlot({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.capacity,
    this.bookedCount = 0,
  });

  bool get isFull => bookedCount >= capacity;
  int get available => capacity - bookedCount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'startTime': startTime,
        'endTime': endTime,
        'capacity': capacity,
        'bookedCount': bookedCount,
      };

  factory TimeSlot.fromJson(Map<String, dynamic> j) => TimeSlot(
        id: j['id'],
        startTime: j['startTime'],
        endTime: j['endTime'],
        capacity: j['capacity'],
        bookedCount: j['bookedCount'] ?? 0,
      );
}

// ── Availability Day ──────────────────────────────────────────────────────────

class AvailabilityDay {
  final String id;
  DateTime date;
  List<TimeSlot> slots;
  bool isPublished;

  AvailabilityDay({
    required this.id,
    required this.date,
    required this.slots,
    this.isPublished = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'slots': slots.map((s) => s.toJson()).toList(),
        'isPublished': isPublished,
      };

  factory AvailabilityDay.fromJson(Map<String, dynamic> j) => AvailabilityDay(
        id: j['id'],
        date: DateTime.parse(j['date']),
        slots: (j['slots'] as List).map((s) => TimeSlot.fromJson(s)).toList(),
        isPublished: j['isPublished'] ?? false,
      );
}

// ── Booking ───────────────────────────────────────────────────────────────────

enum BookingStatus { pending, confirmed, processing, ready, completed, cancelled }

extension BookingStatusX on BookingStatus {
  String get label => switch (this) {
        BookingStatus.pending => 'Pending',
        BookingStatus.confirmed => 'Confirmed',
        BookingStatus.processing => 'Processing',
        BookingStatus.ready => 'Ready',
        BookingStatus.completed => 'Completed',
        BookingStatus.cancelled => 'Cancelled',
      };
}

class Booking {
  final String id;
  final String reference;
  final String providerId;
  final String serviceId;
  final String availabilityDayId;
  final String slotId;
  final DateTime bookingDate;
  final String slotStartTime;
  final String slotEndTime;
  String customerName;
  String customerPhone;
  String? notes;
  BookingStatus status;
  final DateTime createdAt;

  Booking({
    required this.id,
    required this.reference,
    required this.providerId,
    required this.serviceId,
    required this.availabilityDayId,
    required this.slotId,
    required this.bookingDate,
    required this.slotStartTime,
    required this.slotEndTime,
    required this.customerName,
    required this.customerPhone,
    this.notes,
    this.status = BookingStatus.pending,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'reference': reference,
        'providerId': providerId,
        'serviceId': serviceId,
        'availabilityDayId': availabilityDayId,
        'slotId': slotId,
        'bookingDate': bookingDate.toIso8601String(),
        'slotStartTime': slotStartTime,
        'slotEndTime': slotEndTime,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'notes': notes,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j['id'],
        reference: j['reference'],
        providerId: j['providerId'],
        serviceId: j['serviceId'],
        availabilityDayId: j['availabilityDayId'],
        slotId: j['slotId'],
        bookingDate: DateTime.parse(j['bookingDate']),
        slotStartTime: j['slotStartTime'],
        slotEndTime: j['slotEndTime'],
        customerName: j['customerName'],
        customerPhone: j['customerPhone'],
        notes: j['notes'],
        status: BookingStatus.values.byName(j['status']),
        createdAt: DateTime.parse(j['createdAt']),
      );
}

// ── Sale ──────────────────────────────────────────────────────────────────────

enum SaleStatus { received, processing, ready, completed, cancelled }

extension SaleStatusX on SaleStatus {
  String get label => switch (this) {
        SaleStatus.received => 'Received',
        SaleStatus.processing => 'Processing',
        SaleStatus.ready => 'Ready',
        SaleStatus.completed => 'Completed',
        SaleStatus.cancelled => 'Cancelled',
      };
}

enum PaymentStatus { pending, partial, completed }

extension PaymentStatusX on PaymentStatus {
  String get label => switch (this) {
        PaymentStatus.pending => 'Pending',
        PaymentStatus.partial => 'Partial',
        PaymentStatus.completed => 'Paid',
      };
}

class SaleItem {
  final String serviceId;
  final String serviceName;
  final double unitPrice;
  int quantity;

  SaleItem({
    required this.serviceId,
    required this.serviceName,
    required this.unitPrice,
    this.quantity = 1,
  });

  double get total => unitPrice * quantity;

  Map<String, dynamic> toJson() => {
        'serviceId': serviceId,
        'serviceName': serviceName,
        'unitPrice': unitPrice,
        'quantity': quantity,
      };

  factory SaleItem.fromJson(Map<String, dynamic> j) => SaleItem(
        serviceId: j['serviceId'],
        serviceName: j['serviceName'],
        unitPrice: (j['unitPrice'] as num).toDouble(),
        quantity: j['quantity'],
      );
}

class Sale {
  final String id;
  final String reference;
  final String providerId;
  String customerName;
  String customerPhone;
  List<SaleItem> items;
  SaleStatus status;
  PaymentStatus paymentStatus;
  String? bookingId;
  String? notes;
  final DateTime createdAt;

  Sale({
    required this.id,
    required this.reference,
    required this.providerId,
    required this.customerName,
    required this.customerPhone,
    required this.items,
    this.status = SaleStatus.received,
    this.paymentStatus = PaymentStatus.pending,
    this.bookingId,
    this.notes,
    required this.createdAt,
  });

  double get total => items.fold(0, (s, i) => s + i.total);

  Map<String, dynamic> toJson() => {
        'id': id,
        'reference': reference,
        'providerId': providerId,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'items': items.map((i) => i.toJson()).toList(),
        'status': status.name,
        'paymentStatus': paymentStatus.name,
        'bookingId': bookingId,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Sale.fromJson(Map<String, dynamic> j) => Sale(
        id: j['id'],
        reference: j['reference'],
        providerId: j['providerId'],
        customerName: j['customerName'],
        customerPhone: j['customerPhone'],
        items: (j['items'] as List).map((i) => SaleItem.fromJson(i)).toList(),
        status: SaleStatus.values.byName(j['status']),
        paymentStatus: PaymentStatus.values.byName(j['paymentStatus']),
        bookingId: j['bookingId'],
        notes: j['notes'],
        createdAt: DateTime.parse(j['createdAt']),
      );
}

// ── Expense ───────────────────────────────────────────────────────────────────

class Expense {
  final String id;
  final String providerId;
  String description;
  double amount;
  String category;
  DateTime date;
  String paymentMethod;
  String? notes;
  final DateTime createdAt;

  Expense({
    required this.id,
    required this.providerId,
    required this.description,
    required this.amount,
    required this.category,
    required this.date,
    required this.paymentMethod,
    this.notes,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'providerId': providerId,
        'description': description,
        'amount': amount,
        'category': category,
        'date': date.toIso8601String(),
        'paymentMethod': paymentMethod,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Expense.fromJson(Map<String, dynamic> j) => Expense(
        id: j['id'],
        providerId: j['providerId'],
        description: j['description'],
        amount: (j['amount'] as num).toDouble(),
        category: j['category'],
        date: DateTime.parse(j['date']),
        paymentMethod: j['paymentMethod'],
        notes: j['notes'],
        createdAt: DateTime.parse(j['createdAt']),
      );
}

// ── Provider Profile ──────────────────────────────────────────────────────────

class LaundryProvider {
  final String id;
  String name;
  String phone;
  String address;
  String? description;
  String pin; // simple auth
  List<LaundryService> services;
  List<Category> categories;
  List<AvailabilityDay> availability;
  List<Booking> bookings;
  List<Sale> sales;
  List<Expense> expenses;
  bool isProfileComplete;

  LaundryProvider({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    this.description,
    required this.pin,
    List<LaundryService>? services,
    List<Category>? categories,
    List<AvailabilityDay>? availability,
    List<Booking>? bookings,
    List<Sale>? sales,
    List<Expense>? expenses,
    this.isProfileComplete = false,
  })  : services = services ?? [],
        categories = categories ?? [],
        availability = availability ?? [],
        bookings = bookings ?? [],
        sales = sales ?? [],
        expenses = expenses ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'address': address,
        'description': description,
        'pin': pin,
        'services': services.map((s) => s.toJson()).toList(),
        'categories': categories.map((c) => c.toJson()).toList(),
        'availability': availability.map((a) => a.toJson()).toList(),
        'bookings': bookings.map((b) => b.toJson()).toList(),
        'sales': sales.map((s) => s.toJson()).toList(),
        'expenses': expenses.map((e) => e.toJson()).toList(),
        'isProfileComplete': isProfileComplete,
      };

  factory LaundryProvider.fromJson(Map<String, dynamic> j) => LaundryProvider(
        id: j['id'],
        name: j['name'],
        phone: j['phone'],
        address: j['address'],
        description: j['description'],
        pin: j['pin'],
        services: (j['services'] as List)
            .map((s) => LaundryService.fromJson(s))
            .toList(),
        categories: (j['categories'] as List)
            .map((c) => Category.fromJson(c))
            .toList(),
        availability: (j['availability'] as List)
            .map((a) => AvailabilityDay.fromJson(a))
            .toList(),
        bookings:
            (j['bookings'] as List).map((b) => Booking.fromJson(b)).toList(),
        sales: (j['sales'] as List).map((s) => Sale.fromJson(s)).toList(),
        expenses:
            (j['expenses'] as List).map((e) => Expense.fromJson(e)).toList(),
        isProfileComplete: j['isProfileComplete'] ?? false,
      );
}
