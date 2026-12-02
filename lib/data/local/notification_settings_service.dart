import 'package:flutter/foundation.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:flutter_bloc_template/domain/entity/enum/enum.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pilihan notifikasi pengguna, disimpan per akun di perangkat ini.
///
/// Ini baru menyimpan preferensi. Notifikasi push sungguhan membutuhkan
/// Firebase Cloud Messaging, yang belum dipasang di aplikasi ini.
class NotificationSettingsService extends ChangeNotifier {
  NotificationSettingsService._();

  static final NotificationSettingsService instance =
      NotificationSettingsService._();

  /// Pengaturan yang menyala secara default untuk akun baru.
  static const _defaults = {
    NotificationSetting.general,
    NotificationSetting.sound,
    NotificationSetting.vibrate,
    NotificationSetting.payments,
    NotificationSetting.appUpdates,
  };

  SharedPreferences? _prefs;
  String? _loadedKey;
  Set<NotificationSetting> _enabled = {..._defaults};

  String get _key =>
      'notification_settings_${LocalAuthService.instance.currentUser?.id ?? 'guest'}';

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
    final saved = prefs.getStringList(key);
    if (saved == null) {
      _enabled = {..._defaults};
      return;
    }
    _enabled =
        NotificationSetting.values.where((e) => saved.contains(e.name)).toSet();
  }

  bool isEnabled(NotificationSetting setting) {
    _reloadIfNeeded();
    return _enabled.contains(setting);
  }

  Future<void> toggle(NotificationSetting setting) async {
    _reloadIfNeeded();
    if (!_enabled.add(setting)) _enabled.remove(setting);
    notifyListeners();
    await _prefs?.setStringList(_key, _enabled.map((e) => e.name).toList());
  }
}
