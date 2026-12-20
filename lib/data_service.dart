import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

/// Sitedeki `js/data.js` demo veri servisinin Dart karşılığı.
/// Sunucuya geçerken aynı metotları ve dönüş biçimlerini sağlayan bir
/// API istemcisi ile değiştirilebilir.
class Account {
  const Account(this.id, this.name, this.email, this.initials);
  final String id;
  final String name;
  final String email;
  final String initials;
}

class VaultFile {
  const VaultFile(this.id, this.name, this.days);
  final String id;
  final String name;
  final int days;
}

class Report {
  const Report(this.connections, this.totalFiles);
  final List<DateTime> connections;
  final int totalFiles;
}

class _StoredFile {
  _StoredFile(this.owner, this.id, this.name, this.expires);
  final String owner;
  final String id;
  final String name;
  final int expires;

  Map<String, dynamic> toJson() => {
    'owner': owner,
    'id': id,
    'name': name,
    'expires': expires,
  };

  static _StoredFile fromJson(Map<String, dynamic> j) => _StoredFile(
    (j['owner'] as String?) ?? 'demo',
    j['id'] as String,
    j['name'] as String,
    (j['expires'] as num).toInt(),
  );
}

class DataException implements Exception {
  DataException(this.message);
  final String message;
  @override
  String toString() => message;
}

class DataService {
  DataService._(this._prefs);

  static const _key = 'zx-tr.demo.v1';
  static const _day = 86400000;

  static const accounts = [
    Account('demo', 'Demo Kullanıcı', 'demo@example.com', 'DK'),
    Account('guest', 'Misafir Kullanıcı', 'misafir@example.com', 'MK'),
  ];

  final SharedPreferences _prefs;
  final List<DateTime> _connections = List.generate(
    10,
    (i) => DateTime.now().subtract(Duration(minutes: i * 29 + 4)),
  );
  String? _accountId;
  List<_StoredFile> _files = [];
  List<VaultFile>? _examples;

  static Future<DataService> create() async {
    final prefs = await SharedPreferences.getInstance();
    final service = DataService._(prefs);
    try {
      final raw = prefs.getString(_key);
      if (raw != null) {
        final saved = jsonDecode(raw) as Map<String, dynamic>;
        service._accountId = saved['accountId'] as String?;
        service._files = (saved['files'] as List? ?? [])
            .map((e) => _StoredFile.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      // Bozuk kayıt: oturum bellekte devam eder.
    }
    return service;
  }

  int get _now => DateTime.now().millisecondsSinceEpoch;

  Future<List<VaultFile>> _loadExamples() async {
    if (_examples == null) {
      final raw = await rootBundle.loadString('assets/data/files.json');
      _examples = (jsonDecode(raw) as List)
          .map(
            (e) => VaultFile(
              e['id'] as String,
              e['name'] as String,
              (e['days'] as num).toInt(),
            ),
          )
          .toList();
    }
    return _examples!;
  }

  Future<void> _save() async {
    try {
      await _prefs.setString(
        _key,
        jsonEncode({
          'accountId': _accountId,
          'files': _files.map((f) => f.toJson()).toList(),
        }),
      );
    } catch (_) {
      // Bellekte devam et.
    }
  }

  List<_StoredFile> _activeFiles() =>
      _files.where((f) => f.expires > _now && f.owner == _accountId).toList();

  void _requireLogin() {
    if (!accounts.any((a) => a.id == _accountId)) {
      throw DataException('session');
    }
  }

  Future<List<Account>> listAccounts() async => List.of(accounts);

  Future<Account?> session() async {
    for (final a in accounts) {
      if (a.id == _accountId) return a;
    }
    return null;
  }

  Future<Account> login(String id) async {
    final account = accounts.firstWhere(
      (a) => a.id == id,
      orElse: () => throw DataException('account'),
    );
    _accountId = id;
    await _save();
    return account;
  }

  Future<void> logout() async {
    _accountId = null;
    await _save();
  }

  Future<Report> report() async {
    final samples = await _loadExamples();
    return Report(
      List.of(_connections),
      90 + samples.length + _activeFiles().length,
    );
  }

  Future<List<VaultFile>> listFiles() async {
    _requireLogin();
    final samples = await _loadExamples();
    final uploads = _activeFiles()
        .map((f) => VaultFile(f.id, f.name, ((f.expires - _now) / _day).ceil()))
        .toList();
    return [...uploads, ...samples];
  }

  static final _validName = RegExp(r'\.(tap|tpa|sna)$', caseSensitive: false);

  Future<void> upload(String fileName) async {
    _requireLogin();
    if (!_validName.hasMatch(fileName)) throw DataException('format');
    final rnd = Random();
    final id =
        '${_now.toRadixString(16)}-${rnd.nextInt(1 << 32).toRadixString(16)}';
    final item = _StoredFile(_accountId!, id, fileName, _now + 60 * _day);
    _files = [item, ..._files.where((f) => f.expires > _now)];
    await _save();
  }
}
