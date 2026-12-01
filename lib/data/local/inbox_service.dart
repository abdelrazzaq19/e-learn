import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc_template/data/local/local_auth_service.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Label waktu singkat untuk daftar chat: jam (hari ini), "Yesterday", atau tanggal.
String chatTimeLabel(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff <= 0) return DateFormat('HH:mm').format(d);
  if (diff == 1) return 'Yesterday';
  if (diff < 7) return DateFormat('EEEE').format(d);
  return DateFormat('d MMM').format(d);
}

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.text,
    required this.fromMe,
    DateTime? at,
    this.auto = false,
  }) : at = at ?? DateTime.now();

  final String id;
  final String text;
  final bool fromMe;
  final DateTime at;

  /// True kalau ini balasan otomatis.
  final bool auto;

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'fromMe': fromMe,
        'at': at.toIso8601String(),
        'auto': auto,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: (json['id'] ?? '') as String,
        text: (json['text'] ?? '') as String,
        fromMe: (json['fromMe'] ?? false) as bool,
        at: DateTime.tryParse((json['at'] ?? '') as String),
        auto: (json['auto'] ?? false) as bool,
      );
}

class ChatThread {
  ChatThread({
    required this.id,
    required this.name,
    required this.role,
    required this.messages,
    this.unread = 0,
  });

  final String id;
  final String name;
  final String role;
  final List<ChatMessage> messages;
  int unread;

  ChatMessage? get last => messages.isEmpty ? null : messages.last;

  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'unread': unread,
        'messages': messages.map((e) => e.toJson()).toList(),
      };

  factory ChatThread.fromJson(Map<String, dynamic> json) => ChatThread(
        id: (json['id'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        role: (json['role'] ?? '') as String,
        unread: (json['unread'] ?? 0) as int,
        messages: ((json['messages'] ?? const []) as List)
            .map((e) =>
                ChatMessage.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

enum CallKind { missed, incoming, outgoing }

class CallRecord {
  CallRecord({
    required this.id,
    required this.name,
    required this.role,
    required this.at,
    required this.kind,
    this.minutes = 0,
  });

  final String id;
  final String name;
  final String role;
  final DateTime at;
  final CallKind kind;
  final int minutes;

  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'at': at.toIso8601String(),
        'kind': kind.name,
        'minutes': minutes,
      };

  factory CallRecord.fromJson(Map<String, dynamic> json) => CallRecord(
        id: (json['id'] ?? '') as String,
        name: (json['name'] ?? '') as String,
        role: (json['role'] ?? '') as String,
        at: DateTime.tryParse((json['at'] ?? '') as String) ?? DateTime.now(),
        kind: CallKind.values.firstWhere((e) => e.name == json['kind'],
            orElse: () => CallKind.missed),
        minutes: (json['minutes'] ?? 0) as int,
      );
}

/// Chat dan riwayat panggilan, disimpan per akun di perangkat ini.
///
/// Belum ada server chat, jadi percakapan awal berisi contoh data dan balasan
/// mentor berupa balasan otomatis. Ganti kelas ini dengan klien API / Firebase
/// saat layanan chat sungguhan sudah ada.
class InboxService extends ChangeNotifier {
  InboxService._();

  static final InboxService instance = InboxService._();

  static const supportThreadId = 'support';

  /// Naikkan angka ini kalau daftar contoh di bawah ditambah. Akun lama akan
  /// mendapat percakapan / panggilan baru tanpa menghapus yang sudah ada.
  static const _seedVersion = 2;

  SharedPreferences? _prefs;
  String? _loadedKey;
  String? _openThreadId;
  List<ChatThread> _threads = [];
  List<CallRecord> _calls = [];

  String get _key =>
      'inbox_${LocalAuthService.instance.currentUser?.id ?? 'guest'}';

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
    _threads = [];
    _calls = [];
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      _seed();
      _persist();
      return;
    }
    try {
      final data = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      _threads = ((data['threads'] ?? const []) as List)
          .map((e) => ChatThread.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      _calls = ((data['calls'] ?? const []) as List)
          .map((e) => CallRecord.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      final version = ((data['seedVersion'] ?? 1) as num).toInt();
      if (version < _seedVersion) {
        final threadIds = _threads.map((e) => e.id).toSet();
        _threads.addAll(_seedThreads().where((t) => !threadIds.contains(t.id)));
        final callIds = _calls.map((e) => e.id).toSet();
        _calls.addAll(_seedCalls().where((c) => !callIds.contains(c.id)));
        _persist();
      }
    } catch (_) {
      _threads = [];
      _calls = [];
    }
  }

  void _seed() {
    _threads = _seedThreads();
    _calls = _seedCalls();
  }

  List<ChatThread> _seedThreads() {
    final now = DateTime.now();
    ChatMessage msg(String id, String text,
            {required bool me, required Duration ago}) =>
        ChatMessage(id: id, text: text, fromMe: me, at: now.subtract(ago));

    return [
      ChatThread(
        id: supportThreadId,
        name: 'LMS Support',
        role: 'Help center',
        unread: 1,
        messages: [
          msg('s1',
              'Welcome to LMS App! Reply here if you need help with your account or courses.',
              me: false, ago: const Duration(minutes: 20)),
        ],
      ),
      ChatThread(
        id: 'local-mentor-rina',
        name: 'Rina Kartika',
        role: 'Senior Backend Engineer',
        unread: 1,
        messages: [
          msg('r1', 'Hi! How is the Python course going so far?',
              me: false, ago: const Duration(hours: 5, minutes: 10)),
          msg('r2', 'Going well, I just finished the functions lesson.',
              me: true, ago: const Duration(hours: 5)),
          msg('r3',
              'Nice! Do not forget to try the practice exercise at the end of each lesson.',
              me: false, ago: const Duration(hours: 4, minutes: 45)),
        ],
      ),
      ChatThread(
        id: 'billing',
        name: 'LMS Billing',
        role: 'Payments and receipts',
        unread: 1,
        messages: [
          msg('bl1',
              'Your e-receipts are available in the Transaction tab. Tap any course there to see the details.',
              me: false, ago: const Duration(hours: 9)),
        ],
      ),
      ChatThread(
        id: 'local-mentor-tika',
        name: 'Tika Maharani',
        role: 'Digital Marketing Strategist',
        unread: 2,
        messages: [
          msg('t1', 'I put together a checklist for your first campaign plan.',
              me: false, ago: const Duration(hours: 22)),
          msg('t2',
              'Start with your target audience, then pick one channel to test.',
              me: false, ago: const Duration(hours: 21, minutes: 50)),
        ],
      ),
      ChatThread(
        id: 'local-mentor-nadia',
        name: 'Nadia Putri',
        role: 'Lead UI/UX Designer',
        messages: [
          msg('n1', 'Could you share your wireframe so I can take a look?',
              me: false, ago: const Duration(days: 1, hours: 3)),
          msg('n2', 'Sure, I will upload it tonight.',
              me: true, ago: const Duration(days: 1, hours: 2)),
          msg('n3', 'Great, looking forward to it.',
              me: false, ago: const Duration(days: 1, hours: 1)),
        ],
      ),
      ChatThread(
        id: 'local-mentor-yoga',
        name: 'Yoga Saputra',
        role: 'Cloud & DevOps Engineer',
        messages: [
          msg('y1', 'Did you manage to run the Docker container?',
              me: false, ago: const Duration(days: 2, hours: 4)),
          msg('y2', 'Yes, it works now. The port mapping was the issue.',
              me: true, ago: const Duration(days: 2, hours: 3)),
          msg('y3', 'That is the most common one. Nice work!',
              me: false, ago: const Duration(days: 2, hours: 2)),
        ],
      ),
      ChatThread(
        id: 'local-mentor-bagas',
        name: 'Bagas Wibowo',
        role: 'Brand Designer',
        unread: 1,
        messages: [
          msg('b1',
              'Your logo draft looks promising. Want to go over the color palette together?',
              me: false, ago: const Duration(days: 2, hours: 9)),
        ],
      ),
      ChatThread(
        id: 'local-mentor-dimas',
        name: 'Dimas Prasetyo',
        role: 'Mobile Developer',
        messages: [
          msg('d1', 'Let me know if the project setup works on your machine.',
              me: false, ago: const Duration(days: 3)),
        ],
      ),
      ChatThread(
        id: 'local-mentor-laras',
        name: 'Laras Anggraini',
        role: 'Data Scientist',
        messages: [
          msg('l1', 'I shared a sample dataset for the Pandas exercise.',
              me: false, ago: const Duration(days: 4, hours: 6)),
          msg('l2', 'Thanks! I will try it this weekend.',
              me: true, ago: const Duration(days: 4, hours: 5)),
        ],
      ),
      ChatThread(
        id: 'local-mentor-fajar',
        name: 'Fajar Nugroho',
        role: 'Startup Founder',
        messages: [
          msg('f1', 'How is your business idea coming along?',
              me: false, ago: const Duration(days: 5, hours: 2)),
          msg('f2', 'Still validating it with a few friends.',
              me: true, ago: const Duration(days: 5, hours: 1)),
          msg('f3',
              'Good start. Now try to talk to ten real potential customers this week.',
              me: false, ago: const Duration(days: 5)),
        ],
      ),
      ChatThread(
        id: 'career',
        name: 'LMS Career Center',
        role: 'Certificates and career tips',
        messages: [
          msg('cc1',
              'Finish every lesson of a course to unlock its completion badge. Keep your streak going!',
              me: false, ago: const Duration(days: 7)),
        ],
      ),
    ];
  }

  List<CallRecord> _seedCalls() {
    final now = DateTime.now();
    CallRecord call(
            String id, String name, String role, CallKind kind, Duration ago,
            {int minutes = 0}) =>
        CallRecord(
            id: id,
            name: name,
            role: role,
            at: now.subtract(ago),
            kind: kind,
            minutes: minutes);

    return [
      call('c1', 'Rina Kartika', 'Senior Backend Engineer', CallKind.missed,
          const Duration(days: 1, hours: 2)),
      call('c2', 'Nadia Putri', 'Lead UI/UX Designer', CallKind.outgoing,
          const Duration(days: 3, hours: 4),
          minutes: 12),
      call('c3', 'Dimas Prasetyo', 'Mobile Developer', CallKind.incoming,
          const Duration(days: 5, hours: 1),
          minutes: 8),
      call('c4', 'Laras Anggraini', 'Data Scientist', CallKind.missed,
          const Duration(days: 8)),
      call('c5', 'Tika Maharani', 'Digital Marketing Strategist',
          CallKind.outgoing, const Duration(days: 10, hours: 3),
          minutes: 15),
      call('c6', 'Fajar Nugroho', 'Startup Founder', CallKind.incoming,
          const Duration(days: 11, hours: 5),
          minutes: 20),
      call('c7', 'Yoga Saputra', 'Cloud & DevOps Engineer', CallKind.missed,
          const Duration(days: 12, hours: 1)),
      call('c8', 'Bagas Wibowo', 'Brand Designer', CallKind.outgoing,
          const Duration(days: 14, hours: 2),
          minutes: 6),
      call('c9', 'Rina Kartika', 'Senior Backend Engineer', CallKind.incoming,
          const Duration(days: 16, hours: 4),
          minutes: 25),
      call('c10', 'Nadia Putri', 'Lead UI/UX Designer', CallKind.missed,
          const Duration(days: 18)),
      call('c11', 'Laras Anggraini', 'Data Scientist', CallKind.outgoing,
          const Duration(days: 20, hours: 6),
          minutes: 10),
      call('c12', 'Dimas Prasetyo', 'Mobile Developer', CallKind.missed,
          const Duration(days: 22, hours: 3)),
    ];
  }

  // ---------------------------------------------------------------------------
  // Baca
  // ---------------------------------------------------------------------------

  /// Percakapan terbaru di atas.
  List<ChatThread> get threads {
    _reloadIfNeeded();
    final list = List<ChatThread>.from(_threads);
    list.sort((a, b) {
      final at = a.last?.at ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bt = b.last?.at ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bt.compareTo(at);
    });
    return list;
  }

  List<CallRecord> get calls {
    _reloadIfNeeded();
    final list = List<CallRecord>.from(_calls);
    list.sort((a, b) => b.at.compareTo(a.at));
    return list;
  }

  int get totalUnread => threads.fold<int>(0, (sum, t) => sum + t.unread);

  ChatThread? thread(String id) {
    _reloadIfNeeded();
    for (final t in _threads) {
      if (t.id == id) return t;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Aksi
  // ---------------------------------------------------------------------------

  void openThread(String id) {
    _openThreadId = id;
    markRead(id);
  }

  void closeThread() {
    _openThreadId = null;
  }

  void markRead(String id) {
    final t = thread(id);
    if (t == null || t.unread == 0) return;
    t.unread = 0;
    _persist();
    notifyListeners();
  }

  void markAllRead() {
    var changed = false;
    for (final t in _threads) {
      if (t.unread > 0) {
        t.unread = 0;
        changed = true;
      }
    }
    if (!changed) return;
    _persist();
    notifyListeners();
  }

  void send(String threadId, String text) {
    final clean = text.trim();
    final t = thread(threadId);
    if (clean.isEmpty || t == null) return;
    t.messages.add(ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: clean,
        fromMe: true));
    _persist();
    notifyListeners();
    _scheduleAutoReply(threadId);
  }

  void _scheduleAutoReply(String threadId) {
    final t = thread(threadId);
    if (t == null) return;
    // Jangan menumpuk balasan otomatis kalau balasan sebelumnya belum dijawab.
    final recent = t.messages.reversed.take(3).toList();
    if (recent.any((m) => m.auto)) return;

    final key = _loadedKey;
    Future<void>.delayed(const Duration(milliseconds: 1400), () {
      if (_loadedKey != key) return; // akun sudah berganti
      final target = thread(threadId);
      if (target == null) return;
      final isSupport = threadId == supportThreadId;
      target.messages.add(ChatMessage(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        text: isSupport
            ? 'Thanks for reaching out! This is an automatic reply. Our team will get back to you within 1 working day.'
            : 'Thanks for your message! This is an automatic reply. I will get back to you within 24 hours.',
        fromMe: false,
        auto: true,
      ));
      if (_openThreadId != threadId) target.unread += 1;
      _persist();
      notifyListeners();
    });
  }

  Future<void> _persist() async {
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(
      _key,
      jsonEncode({
        'seedVersion': _seedVersion,
        'threads': _threads.map((e) => e.toJson()).toList(),
        'calls': _calls.map((e) => e.toJson()).toList(),
      }),
    );
  }
}
