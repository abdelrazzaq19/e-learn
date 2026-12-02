import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PaymentKind { card, ewallet }

class PaymentMethod {
  PaymentMethod({
    required this.id,
    required this.kind,
    required this.title,
    required this.detail,
    this.holder = '',
    this.expiry = '',
    this.isDefault = false,
  });

  final String id;
  final PaymentKind kind;

  /// Merek kartu (Visa, Mastercard, ...) atau nama e-wallet.
  final String title;

  /// Hanya 4 digit terakhir, contoh: "•••• 4242".
  final String detail;
  final String holder;
  final String expiry;
  bool isDefault;

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'title': title,
        'detail': detail,
        'holder': holder,
        'expiry': expiry,
        'isDefault': isDefault,
      };

  factory PaymentMethod.fromJson(Map<String, dynamic> json) => PaymentMethod(
        id: (json['id'] ?? '') as String,
        kind: PaymentKind.values.firstWhere((e) => e.name == json['kind'],
            orElse: () => PaymentKind.card),
        title: (json['title'] ?? '') as String,
        detail: (json['detail'] ?? '') as String,
        holder: (json['holder'] ?? '') as String,
        expiry: (json['expiry'] ?? '') as String,
        isDefault: (json['isDefault'] ?? false) as bool,
      );
}

/// Metode pembayaran milik pengguna, disimpan per akun di perangkat ini.
///
/// Nomor kartu lengkap dan CVV tidak pernah disimpan, hanya merek dan 4 digit
/// terakhir. Belum ada pemrosesan pembayaran sungguhan di aplikasi ini.
class PaymentMethodsService extends ChangeNotifier {
  PaymentMethodsService._();

  static final PaymentMethodsService instance = PaymentMethodsService._();

  SharedPreferences? _prefs;
  String? _loadedKey;
  List<PaymentMethod> _items = [];

  String get _key =>
      'payment_methods_${LocalAuthService.instance.currentUser?.id ?? 'guest'}';

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    _reloadIfNeeded();
    notifyListeners();
  }

  void _reloadIfNeeded() {
    final prefs = _prefs;
    if (prefs == null) return;
    final key = _key;
    if (_loadedKey == key) return;
    _loadedKey = key;
    _items = [];
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return;
    try {
      _items = (jsonDecode(raw) as List)
          .map((e) =>
              PaymentMethod.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      _items = [];
    }
  }

  List<PaymentMethod> get methods {
    _reloadIfNeeded();
    return List.unmodifiable(_items);
  }

  Future<void> add(PaymentMethod method) async {
    _reloadIfNeeded();
    // Metode pertama otomatis menjadi default.
    if (_items.isEmpty) method.isDefault = true;
    if (method.isDefault) {
      for (final m in _items) {
        m.isDefault = false;
      }
    }
    _items.add(method);
    await _persist();
  }

  Future<void> setDefault(String id) async {
    _reloadIfNeeded();
    for (final m in _items) {
      m.isDefault = m.id == id;
    }
    await _persist();
  }

  /// Menghapus metode. Mengembalikan posisi lamanya supaya bisa di-undo.
  Future<int> remove(String id) async {
    _reloadIfNeeded();
    final index = _items.indexWhere((m) => m.id == id);
    if (index < 0) return -1;
    final removed = _items.removeAt(index);
    if (removed.isDefault && _items.isNotEmpty) _items.first.isDefault = true;
    await _persist();
    return index;
  }

  Future<void> restore(PaymentMethod method, int index) async {
    _reloadIfNeeded();
    if (_items.any((m) => m.id == method.id)) return;
    _items.insert(index.clamp(0, _items.length), method);
    if (!_items.any((m) => m.isDefault)) _items.first.isDefault = true;
    await _persist();
  }

  Future<void> _persist() async {
    await _prefs?.setString(
        _key, jsonEncode(_items.map((e) => e.toJson()).toList()));
    notifyListeners();
  }
}
