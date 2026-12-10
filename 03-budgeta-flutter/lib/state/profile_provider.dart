import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileProvider extends ChangeNotifier {
  static const _keyName = 'budgeta_user_name';
  static const _keyEmail = 'budgeta_user_email';
  static const _keyPhotoPath = 'budgeta_user_photo_path';
  static const _keyAddress = 'budgeta_user_address';
  static const _keyBio = 'budgeta_user_bio';
  static const _keyAuthMethod = 'budgeta_user_auth_method';
  static const _keyLoggedIn = 'budgeta_user_logged_in';

  final SupabaseClient _supabase = Supabase.instance.client;

  String _name = '';
  String _email = '';
  String _photoPath = '';
  String _address = '';
  String _bio = '';
  String _authMethod = 'email';
  bool _loggedIn = false;

  String get name => _name;
  String get email => _email;
  String get photoPath => _photoPath;
  String get address => _address;
  String get bio => _bio;
  String get authMethod => _authMethod;
  bool get hasAccount => _email.isNotEmpty;
  bool get isLoggedIn => _loggedIn;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _name = prefs.getString(_keyName) ?? '';
    _email = prefs.getString(_keyEmail) ?? '';
    _photoPath = prefs.getString(_keyPhotoPath) ?? '';
    _address = prefs.getString(_keyAddress) ?? '';
    _bio = prefs.getString(_keyBio) ?? '';
    _authMethod = prefs.getString(_keyAuthMethod) ?? 'email';
    _loggedIn = prefs.getBool(_keyLoggedIn) ?? false;

    final user = _supabase.auth.currentUser;
    if (user != null) {
      _loggedIn = true;
      _email = user.email ?? _email;
      final provider = user.appMetadata['provider'] ?? 'email';
      _authMethod = provider == 'anonymous' ? 'anonymous' : provider.toString();
      await _loadFromCloud();
    }

    notifyListeners();
  }

  Future<void> _loadFromCloud() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final response = await _supabase
          .from('users')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      if (response == null) return;

      _name = (response['name'] as String?) ?? _name;
      _photoPath = (response['photo_path'] as String?) ?? _photoPath;
      _address = (response['address'] as String?) ?? _address;
      _bio = (response['bio'] as String?) ?? _bio;
      _authMethod = (response['auth_method'] as String?) ?? _authMethod;
      await _saveLocal();
    } catch (_) {
      // Keep the cached profile if cloud read fails.
    }
  }

  Future<void> _saveLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, _name);
    await prefs.setString(_keyEmail, _email);
    await prefs.setString(_keyPhotoPath, _photoPath);
    await prefs.setString(_keyAddress, _address);
    await prefs.setString(_keyBio, _bio);
    await prefs.setString(_keyAuthMethod, _authMethod);
    await prefs.setBool(_keyLoggedIn, _loggedIn);
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': name.trim()},
      );
      final user = response.user;
      if (user == null) return false;

      _name = name.trim();
      _email = email.trim();
      _address = '';
      _bio = '';
      _photoPath = '';
      _authMethod = 'email';
      _loggedIn = true;

      await _saveProfileToCloud();
      await _saveLocal();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final user = response.user;
      if (user == null) return false;

      _loggedIn = true;
      await _loadFromCloud();
      await _saveLocal();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> loginWithGoogle({required String name, required String email}) async {
    try {
      if (email == 'guest@budgeta.app') {
        final response = await _supabase.auth.signInAnonymously();
        final user = response.user;
        if (user == null) return false;

        _name = 'Tamu';
        _email = '';
        _authMethod = 'anonymous';
        _loggedIn = true;
        await _saveProfileToCloud();
        await _saveLocal();
        notifyListeners();
        return true;
      }

      await _supabase.auth.signInWithOAuth(OAuthProvider.google);
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    String? password,
    String? photoPath,
    String? address,
    String? bio,
  }) async {
    _name = name.trim();
    _email = email.trim();
    if (photoPath != null) {
      _photoPath = photoPath;
    }
    if (address != null) {
      _address = address.trim();
    }
    if (bio != null) {
      _bio = bio.trim();
    }

    try {
      await _saveProfileToCloud();
    } catch (_) {
      // Ignore update errors and keep local profile.
    }

    await _saveLocal();
    notifyListeners();
  }

  Future<void> _saveProfileToCloud() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      await _supabase.from('users').upsert({
        'id': user.id,
        'name': _name,
        'email': _email,
        'photo_path': _photoPath,
        'address': _address,
        'bio': _bio,
        'auth_method': _authMethod,
      }, onConflict: 'id');
    } catch (_) {
      // Ignore cloud write errors and keep local cache.
    }
  }

  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
    } catch (_) {
      // ignore
    }

    _loggedIn = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyLoggedIn, false);
    notifyListeners();
  }
}
