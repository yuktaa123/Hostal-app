import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a monthly fee record in the `fees/{feeId}` collection.
class FeeModel {
  const FeeModel({
    required this.id,
    required this.studentId,
    required this.month,
    required this.year,
    required this.rentAmount,
    required this.messAmount,
    required this.electricityAmount,
    required this.maintenanceAmount,
    required this.totalAmount,
    required this.paidAmount,
    required this.status,
    required this.dueDate,
    required this.createdAt,
    this.studentName,
    this.paymentHistory = const [],
  });

  final String id;
  final String studentId;
  final int month;   // 1–12
  final int year;    // e.g. 2025

  final double rentAmount;
  final double messAmount;
  final double electricityAmount;
  final double maintenanceAmount;
  final double totalAmount;
  final double paidAmount;

  /// 'paid' | 'unpaid' | 'partial'
  final String status;

  final DateTime dueDate;
  final DateTime createdAt;

  // Denormalised
  final String? studentName;

  final List<PaymentRecord> paymentHistory;

  double get dueAmount => totalAmount - paidAmount;
  bool get isPaid => status == 'paid';
  bool get isOverdue => dueDate.isBefore(DateTime.now()) && !isPaid;

  // ─── Firestore Serialisation ─────────────────────────────

  factory FeeModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final historyList =
        (data['paymentHistory'] as List<dynamic>? ?? [])
            .map((e) => PaymentRecord.fromMap(e as Map<String, dynamic>))
            .toList();

    return FeeModel(
      id: doc.id,
      studentId: data['studentId'] as String? ?? '',
      month: (data['month'] as num?)?.toInt() ?? 1,
      year: (data['year'] as num?)?.toInt() ?? DateTime.now().year,
      rentAmount: (data['rentAmount'] as num?)?.toDouble() ?? 0.0,
      messAmount: (data['messAmount'] as num?)?.toDouble() ?? 0.0,
      electricityAmount: (data['electricityAmount'] as num?)?.toDouble() ?? 0.0,
      maintenanceAmount: (data['maintenanceAmount'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (data['paidAmount'] as num?)?.toDouble() ?? 0.0,
      status: data['status'] as String? ?? 'unpaid',
      dueDate: (data['dueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      studentName: data['studentName'] as String?,
      paymentHistory: historyList,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'studentId': studentId,
        'month': month,
        'year': year,
        'rentAmount': rentAmount,
        'messAmount': messAmount,
        'electricityAmount': electricityAmount,
        'maintenanceAmount': maintenanceAmount,
        'totalAmount': totalAmount,
        'paidAmount': paidAmount,
        'status': status,
        'dueDate': Timestamp.fromDate(dueDate),
        'createdAt': Timestamp.fromDate(createdAt),
        'studentName': studentName,
        'paymentHistory': paymentHistory.map((p) => p.toMap()).toList(),
      };

  FeeModel copyWith({
    String? id,
    String? studentId,
    int? month,
    int? year,
    double? rentAmount,
    double? messAmount,
    double? electricityAmount,
    double? maintenanceAmount,
    double? totalAmount,
    double? paidAmount,
    String? status,
    DateTime? dueDate,
    DateTime? createdAt,
    String? studentName,
    List<PaymentRecord>? paymentHistory,
  }) =>
      FeeModel(
        id: id ?? this.id,
        studentId: studentId ?? this.studentId,
        month: month ?? this.month,
        year: year ?? this.year,
        rentAmount: rentAmount ?? this.rentAmount,
        messAmount: messAmount ?? this.messAmount,
        electricityAmount: electricityAmount ?? this.electricityAmount,
        maintenanceAmount: maintenanceAmount ?? this.maintenanceAmount,
        totalAmount: totalAmount ?? this.totalAmount,
        paidAmount: paidAmount ?? this.paidAmount,
        status: status ?? this.status,
        dueDate: dueDate ?? this.dueDate,
        createdAt: createdAt ?? this.createdAt,
        studentName: studentName ?? this.studentName,
        paymentHistory: paymentHistory ?? this.paymentHistory,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeeModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// An individual payment entry inside a fee record.
class PaymentRecord {
  const PaymentRecord({
    required this.amount,
    required this.paidAt,
    required this.method,
    this.transactionId,
    this.note,
  });

  final double amount;
  final DateTime paidAt;

  /// 'online' | 'cash' | 'razorpay'
  final String method;

  final String? transactionId;
  final String? note;

  factory PaymentRecord.fromMap(Map<String, dynamic> map) => PaymentRecord(
        amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
        paidAt: (map['paidAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        method: map['method'] as String? ?? 'cash',
        transactionId: map['transactionId'] as String?,
        note: map['note'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'amount': amount,
        'paidAt': Timestamp.fromDate(paidAt),
        'method': method,
        'transactionId': transactionId,
        'note': note,
      };
}
