// lib/models/emi_model.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class EmiInfo {
  final String deviceId;
  final String customerName;
  final String customerPhone;
  final double totalAmount;
  final double paidAmount;
  final int totalEmis;
  final int paidEmis;
  final double emiAmount;
  final DateTime dueDate;
  final bool isLocked;
  final String productName;
  final String financeCompany;
  final String financePhone;
  final String paymentLink;

  const EmiInfo({
    required this.deviceId,
    required this.customerName,
    required this.customerPhone,
    required this.totalAmount,
    required this.paidAmount,
    required this.totalEmis,
    required this.paidEmis,
    required this.emiAmount,
    required this.dueDate,
    required this.isLocked,
    required this.productName,
    required this.financeCompany,
    required this.financePhone,
    required this.paymentLink,
  });

  // ── Computed ──────────────────────────────────────────────────────────────
  double get remainingAmount   => totalAmount - paidAmount;
  int    get remainingEmis     => totalEmis - paidEmis;
  double get progressPercent   => totalEmis == 0 ? 0 : (paidEmis / totalEmis) * 100;
  bool   get isOverdue         => DateTime.now().isAfter(dueDate) && isLocked;
  int    get daysOverdue       => isOverdue ? DateTime.now().difference(dueDate).inDays : 0;

  // ── JSON ──────────────────────────────────────────────────────────────────
  factory EmiInfo.fromJson(Map<String, dynamic> json) => EmiInfo(
    deviceId:      json['device_id']       as String? ?? '',
    customerName:  json['customer_name']   as String? ?? '',
    customerPhone: json['customer_phone']  as String? ?? '',
    totalAmount:   (json['total_amount']   as num?)?.toDouble() ?? 0,
    paidAmount:    (json['paid_amount']    as num?)?.toDouble() ?? 0,
    totalEmis:     json['total_emis']      as int?    ?? 0,
    paidEmis:      json['paid_emis']       as int?    ?? 0,
    emiAmount:     (json['emi_amount']     as num?)?.toDouble() ?? 0,
    dueDate:       DateTime.parse(json['due_date'] as String? ?? DateTime.now().toIso8601String()),
    isLocked:      json['is_locked']       as bool?   ?? false,
    productName:   json['product_name']    as String? ?? '',
    financeCompany:json['finance_company'] as String? ?? '',
    financePhone:  json['finance_phone']   as String? ?? '',
    paymentLink:   json['payment_link']    as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'device_id':       deviceId,
    'customer_name':   customerName,
    'customer_phone':  customerPhone,
    'total_amount':    totalAmount,
    'paid_amount':     paidAmount,
    'total_emis':      totalEmis,
    'paid_emis':       paidEmis,
    'emi_amount':      emiAmount,
    'due_date':        dueDate.toIso8601String(),
    'is_locked':       isLocked,
    'product_name':    productName,
    'finance_company': financeCompany,
    'finance_phone':   financePhone,
    'payment_link':    paymentLink,
  };

  EmiInfo copyWith({
    String?   deviceId,      String?   customerName,  String?   customerPhone,
    double?   totalAmount,   double?   paidAmount,    int?      totalEmis,
    int?      paidEmis,      double?   emiAmount,     DateTime? dueDate,
    bool?     isLocked,      String?   productName,   String?   financeCompany,
    String?   financePhone,  String?   paymentLink,
  }) => EmiInfo(
    deviceId:       deviceId       ?? this.deviceId,
    customerName:   customerName   ?? this.customerName,
    customerPhone:  customerPhone  ?? this.customerPhone,
    totalAmount:    totalAmount    ?? this.totalAmount,
    paidAmount:     paidAmount     ?? this.paidAmount,
    totalEmis:      totalEmis      ?? this.totalEmis,
    paidEmis:       paidEmis       ?? this.paidEmis,
    emiAmount:      emiAmount      ?? this.emiAmount,
    dueDate:        dueDate        ?? this.dueDate,
    isLocked:       isLocked       ?? this.isLocked,
    productName:    productName    ?? this.productName,
    financeCompany: financeCompany ?? this.financeCompany,
    financePhone:   financePhone   ?? this.financePhone,
    paymentLink:    paymentLink    ?? this.paymentLink,
  );

  // ── SharedPreferences Persistence ────────────────────────────────────────
  static const _key = 'emi_info_current';

  Future<void> saveLocally() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(toJson()));
  }

  static Future<EmiInfo?> loadFromLocal() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      return EmiInfo.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  // Overlay service ke liye data save karo (native SharedPrefs format mein)
  Future<void> saveForOverlay() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('emi_amount', emiAmount.toStringAsFixed(0));
    await prefs.setString('product_name', productName);
    await prefs.setString('finance_phone', financePhone);
    await prefs.setString('payment_link', paymentLink);
    await prefs.setString('due_date',
        '${dueDate.day} ${['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][dueDate.month-1]} ${dueDate.year}');
    await prefs.setInt('paid_emis', paidEmis);
    await prefs.setInt('total_emis', totalEmis);
  }

  // ── Mock ──────────────────────────────────────────────────────────────────
  static EmiInfo mockData() => EmiInfo(
    deviceId:       'DEV_2041',
    customerName:   'Ramesh Sharma',
    customerPhone:  '+91 98765 43210',
    totalAmount:    48000,
    paidAmount:     33600,
    totalEmis:      10,
    paidEmis:       7,
    emiAmount:      4800,
    dueDate:        DateTime.now().subtract(const Duration(days: 6)),
    isLocked:       true,
    productName:    'Redmi Note 13 Pro',
    financeCompany: 'QuickFinance India Pvt. Ltd.',
    financePhone:   '1800-123-4567',
    paymentLink:    'https://pay.quickfinance.in/emi/2041',
  );
}