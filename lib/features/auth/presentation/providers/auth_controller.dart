import 'package:chat_app/core/error/failure.dart';
import 'package:chat_app/features/auth/data/google_login.dart';
import 'package:chat_app/features/auth/data/providers/auth_repository_provider.dart';
import 'package:chat_app/features/auth/domain/entities/user.dart';
import 'package:chat_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

final authControllerProvider = ChangeNotifierProvider<AuthController>((ref) {
  final controller = AuthController(ref);
  controller.restore();
  return controller;
});

class AuthController extends ChangeNotifier {
  AuthController(this._ref);

  final Ref _ref;
  final Map<String, Future<User>> _pendingExchanges = {};

  User? _user;
  bool _loading = false;
  bool _bootstrapping = true;
  bool _waitingGoogle = false;
  String? _error;

  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _loading;
  bool get isBootstrapping => _bootstrapping;
  bool get waitingGoogleLogin => _waitingGoogle;
  String? get error => _error;

  AuthRepository get _repo => _ref.read(authRepositoryProvider);

  Future<void> restore() async {
    _bootstrapping = true;
    notifyListeners();
    try {
      _user = await _repo.restoreSession();
    } finally {
      _bootstrapping = false;
      notifyListeners();
    }
  }

  Future<void> openGoogleLogin() async {
    _error = null;
    _waitingGoogle = true;
    notifyListeners();
    final uri = Uri.parse(googleLoginStartUrl());
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      _waitingGoogle = false;
      _error = 'Không mở được trình duyệt. Thử lại.';
      notifyListeners();
    }
  }

  /// Deep link `chatvcb://login?login_code=` hoặc `login_error=`.
  Future<void> handleGoogleLoginUri(Uri uri) async {
    if (_user != null) return;
    final parsed = parseGoogleLoginCallback(uri);
    if (parsed.error != null && parsed.error!.isNotEmpty) {
      _waitingGoogle = false;
      _loading = false;
      _error = parsed.error;
      notifyListeners();
      return;
    }
    final code = parsed.code;
    if (code == null || code.isEmpty) return;
    await signInWithGoogleCode(code);
  }

  Future<void> signInWithGoogleCode(String code) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      var pending = _pendingExchanges[code];
      pending ??= _repo.signInWithGoogleCode(code);
      _pendingExchanges[code] = pending;
      _user = await pending;
      _pendingExchanges.remove(code);
      _waitingGoogle = false;
    } on Failure catch (e) {
      _error = e.message;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    _user = null;
    _waitingGoogle = false;
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    try {
      _user = await _repo.refreshMe();
      notifyListeners();
    } on Failure catch (e) {
      _error = e.message;
      notifyListeners();
    }
  }

  Future<bool> updateProfile({
    String? name,
    String? email,
    String? password,
    String? currentPassword,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repo.updateProfile(
        name: name,
        email: email,
        password: password,
        currentPassword: currentPassword,
      );
      return true;
    } on Failure catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> uploadAvatar({
    required List<int> bytes,
    required String filename,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _user = await _repo.uploadAvatar(bytes: bytes, filename: filename);
      return true;
    } on Failure catch (e) {
      _error = e.message;
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}