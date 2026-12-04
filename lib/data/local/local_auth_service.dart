import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_bloc_template/domain/entity/user/user_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// On-device accounts and session handling.
///
/// There is no sign-up / password-reset endpoint on the backend, so accounts
/// live on this device only. Passwords are never stored in plain text
/// (salted SHA-256). Swap this class for a real API client when a backend exists.
class LocalAuthService {
  LocalAuthService._();

  static final LocalAuthService instance = LocalAuthService._();

  static const _accountsKey = 'local_accounts_v1';
  static const _sessionKey = 'local_session_email';
  static const _rememberKey = 'local_remember_me';
  static const _lastEmailKey = 'local_last_email';
  static const _onboardingKey = 'local_onboarding_seen';

  late SharedPreferences _prefs;
  Map<String, Map<String, dynamic>> _accounts = {};
  String? _sessionEmail;
  final StreamController<UserEntity> _userController =
      StreamController<UserEntity>.broadcast();

  Stream<UserEntity> get userStream => _userController.stream;

  bool get isLoggedIn => _sessionEmail != null;

  bool get hasSeenOnboarding => _prefs.getBool(_onboardingKey) ?? false;

  /// Email to pre-fill on the login form when the user ticked "Remember me".
  String get rememberedEmail => (_prefs.getBool(_rememberKey) ?? false)
      ? (_prefs.getString(_lastEmailKey) ?? '')
      : '';

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _accounts = _readAccounts();
    final remember = _prefs.getBool(_rememberKey) ?? false;
    final saved = _prefs.getString(_sessionKey);
    if (remember && saved != null && _accounts.containsKey(saved)) {
      _sessionEmail = saved;
    } else {
      _sessionEmail = null;
      await _prefs.remove(_sessionKey);
    }
  }

  Future<void> markOnboardingSeen() => _prefs.setBool(_onboardingKey, true);

  UserEntity? get currentUser {
    final email = _sessionEmail;
    if (email == null) return null;
    final data = _accounts[email];
    if (data == null) return null;
    return _toUser(email, data);
  }

  Future<UserEntity> signUp(
      {required String name,
      required String email,
      required String password}) async {
    final key = _normalize(email);
    if (_accounts.containsKey(key)) {
      throw const AuthFailure('An account with this email already exists.');
    }
    final salt = _newSalt();
    _accounts[key] = {
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'name': name.trim(),
      'salt': salt,
      'hash': _hash(salt, password),
      'createdAt': DateTime.now().toIso8601String(),
    };
    await _saveAccounts();
    await _startSession(key, remember: true);
    return _emitCurrent();
  }

  Future<UserEntity> login(
      {required String email,
      required String password,
      required bool rememberMe}) async {
    final key = _normalize(email);
    final data = _accounts[key];
    if (data == null ||
        data['hash'] != _hash(data['salt'] as String, password)) {
      throw const AuthFailure('Incorrect email or password.');
    }
    await _startSession(key, remember: rememberMe);
    return _emitCurrent();
  }

  Future<void> resetPassword(
      {required String email, required String newPassword}) async {
    final key = _normalize(email);
    final data = _accounts[key];
    if (data == null) {
      throw const AuthFailure('No account found for this email.');
    }
    final salt = _newSalt();
    data['salt'] = salt;
    data['hash'] = _hash(salt, newPassword);
    await _saveAccounts();
  }

  /// Menyalin akun Firebase ke sesi lokal supaya bagian aplikasi lain
  /// (profil, deep link, dsb.) tetap membaca [LocalAuthService].
  Future<UserEntity> signInWithFirebaseUser({
    required String uid,
    required String email,
    required String name,
    String? avatar,
    bool rememberMe = true,
  }) async {
    final key = _normalize(email);
    final data = Map<String, dynamic>.from(_accounts[key] ?? {});
    data['id'] = uid;
    if ((data['name'] ?? '').toString().isEmpty) data['name'] = name.trim();
    if (avatar != null &&
        avatar.isNotEmpty &&
        (data['avatar'] ?? '').toString().isEmpty) {
      data['avatar'] = avatar;
    }
    data['createdAt'] ??= DateTime.now().toIso8601String();
    _accounts[key] = data;
    await _saveAccounts();
    await _startSession(key, remember: rememberMe);
    return _emitCurrent();
  }

  /// Menghapus akun lokal (salinan dari akun Firebase) lalu mengakhiri sesi.
  Future<void> removeLocalAccount(String email) async {
    _accounts.remove(_normalize(email));
    await _saveAccounts();
    if (_prefs.getString(_lastEmailKey) == _normalize(email)) {
      await _prefs.remove(_lastEmailKey);
    }
    await logout();
  }

  Future<void> logout() async {
    _sessionEmail = null;
    await _prefs.remove(_sessionKey);
    try {
      await FirebaseAuth.instance.signOut();
      if (!kIsWeb) await GoogleSignIn.instance.signOut();
    } catch (_) {}
    _userController.add(UserEntity.defaultValue());
  }

  /// Tanggal lahir yang tersimpan, atau null kalau belum diisi.
  DateTime? get savedBirthday {
    final email = _sessionEmail;
    if (email == null) return null;
    return DateTime.tryParse((_accounts[email]?['birthday'] ?? '') as String);
  }

  /// Gender yang tersimpan ('male' / 'female'), atau kosong kalau belum diisi.
  String get savedGender {
    final email = _sessionEmail;
    if (email == null) return '';
    return (_accounts[email]?['gender'] ?? '') as String;
  }

  Future<UserEntity> updateProfile({
    required String name,
    required String email,
    String? phone,
    String? location,
    DateTime? birthday,
    String? gender,

    /// Foto profil. Null = tidak diubah, kosong = hapus foto, selain itu
    /// berisi alamat gambar atau data:image/...;base64,...
    String? avatar,
  }) async {
    final oldKey = _sessionEmail;
    if (oldKey == null || !_accounts.containsKey(oldKey)) {
      throw const AuthFailure('You need to be logged in to edit your profile.');
    }
    final newKey = _normalize(email);
    if (newKey != oldKey && _accounts.containsKey(newKey)) {
      throw const AuthFailure('That email is already used by another account.');
    }
    final data = Map<String, dynamic>.from(_accounts[oldKey]!);
    data['name'] = name.trim();
    if (phone != null) data['phone'] = phone.trim();
    if (location != null) data['location'] = location.trim();
    if (birthday != null) data['birthday'] = birthday.toIso8601String();
    if (gender != null) data['gender'] = gender;
    if (avatar != null) data['avatar'] = avatar;
    _accounts.remove(oldKey);
    _accounts[newKey] = data;
    await _saveAccounts();
    _sessionEmail = newKey;
    await _prefs.setString(_sessionKey, newKey);
    if (_prefs.getString(_lastEmailKey) == oldKey) {
      await _prefs.setString(_lastEmailKey, newKey);
    }
    return _emitCurrent();
  }

  Future<void> _startSession(String key, {required bool remember}) async {
    _sessionEmail = key;
    await _prefs.setString(_sessionKey, key);
    await _prefs.setBool(_rememberKey, remember);
    if (remember) {
      await _prefs.setString(_lastEmailKey, key);
    } else {
      await _prefs.remove(_lastEmailKey);
    }
  }

  UserEntity _emitCurrent() {
    final user = currentUser!;
    _userController.add(user);
    return user;
  }

  UserEntity _toUser(String email, Map<String, dynamic> data) {
    return UserEntity(
      id: (data['id'] ?? email) as String,
      fullName: (data['name'] ?? '') as String,
      email: email,
      avatar: (data['avatar'] ?? '') as String,
      bio: (data['bio'] ?? '') as String,
      phoneNumber: (data['phone'] ?? '') as String,
      birthday: DateTime.tryParse((data['birthday'] ?? '') as String) ??
          DateTime(2000, 1, 1),
      location: (data['location'] ?? '') as String,
      role: 'Student',
    );
  }

  String _normalize(String email) => email.trim().toLowerCase();

  String _newSalt() {
    final random = Random.secure();
    return base64UrlEncode(List<int>.generate(16, (_) => random.nextInt(256)));
  }

  String _hash(String salt, String password) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  Map<String, Map<String, dynamic>> _readAccounts() {
    final raw = _prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded
          .map((k, v) => MapEntry(k, Map<String, dynamic>.from(v as Map)));
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveAccounts() =>
      _prefs.setString(_accountsKey, jsonEncode(_accounts));
}
