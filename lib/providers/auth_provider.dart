import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    // Default to unauthenticated so login/signup screens are shown.
    _isAuthenticated = false;
    _isInitialized = true;
    _currentUid = null;
    _currentEmail = null;
    _displayName = null;
  }

  bool _isAuthenticated = false;
  final bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;
  String? _currentUid;
  String? _currentEmail;
  String? _displayName;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;
  String? get currentUid => _currentUid;
  String? get currentEmail => _currentEmail;
  String? get displayName => _displayName;

  String get profileName {
    if (_displayName != null && _displayName!.trim().isNotEmpty) {
      return _displayName!.trim();
    }

    final email = _currentEmail;
    if (email == null || email.trim().isEmpty) {
      return 'Student';
    }

    final local = email.split('@').first.trim();
    if (local.isEmpty) return 'Student';

    final cleaned = local.replaceAll(RegExp(r'[._\-]+'), ' ');
    final words = cleaned
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .toList();

    return words.join(' ');
  }

  bool get usesGirlyAvatar {
    final email = _currentEmail;
    if (email == null || email.isEmpty) return true;

    final local = email.split('@').first.toLowerCase();
    final femaleHints = [
      'girl',
      'queen',
      'princess',
      'lady',
      'miss',
      'her',
      'she',
      'sister',
      'fatima',
      'sara',
      'ayna',
      'nisa',
      'zara',
      'luna',
    ];
    final maleHints = [
      'boy',
      'king',
      'bro',
      'mister',
      'mr',
      'him',
      'he',
      'brother',
      'ahmed',
      'omar',
      'ali',
      'john',
      'mike',
      'ray',
    ];

    for (final hint in femaleHints) {
      if (local.contains(hint)) return true;
    }
    for (final hint in maleHints) {
      if (local.contains(hint)) return false;
    }

    return local.endsWith('a') || local.endsWith('i');
  }

  Future<void> initialize() async {
    _isInitialized = true;
    notifyListeners();
  }

  Future<bool> signUp({required String email, required String password}) async {
    _isAuthenticated = true;
    _currentUid = 'demo-user-001';
    _currentEmail = email;
    _displayName = email.split('@').first;
    notifyListeners();
    return true;
  }

  Future<bool> signIn({required String email, required String password}) async {
    _isAuthenticated = true;
    _currentUid = 'demo-user-001';
    _currentEmail = email;
    _displayName = email.split('@').first;
    notifyListeners();
    return true;
  }

  Future<bool> sendPasswordResetEmail({required String email}) async {
    // UI-only: pretend the email was sent
    return true;
  }

  Future<void> signOut() async {
    _isAuthenticated = false;
    _currentUid = null;
    _currentEmail = null;
    _displayName = null;
    notifyListeners();
  }

  Future<bool> updateDisplayName({required String displayName}) async {
    _displayName = displayName;
    notifyListeners();
    return true;
  }
}
