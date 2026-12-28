import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:chat_app/features/auth/data/providers/auth_repository_provider.dart';
import 'package:chat_app/features/auth/presentation/providers/auth_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSub;
  bool? _googleReady;

  @override
  void initState() {
    super.initState();
    _listenDeepLinks();
    _loadProviders();
  }

  Future<void> _loadProviders() async {
    try {
      final remote = ref.read(authRemoteDataSourceProvider);
      final providers = await remote.authProviders();
      if (mounted) setState(() => _googleReady = providers.google);
    } catch (_) {
      if (mounted) setState(() => _googleReady = true);
    }
  }

  Future<void> _listenDeepLinks() async {
    final initial = await _appLinks.getInitialLink();
    if (initial != null && mounted) {
      unawaited(
        ref.read(authControllerProvider.notifier).handleGoogleLoginUri(initial),
      );
    }
    _linkSub = _appLinks.uriLinkStream.listen((uri) {
      ref.read(authControllerProvider.notifier).handleGoogleLoginUri(uri);
    });
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final primary = Theme.of(context).colorScheme.primary;
    final googleEnabled = _googleReady != false && !auth.isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const _LoginHeader(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Dùng tài khoản Google đã được admin cấp quyền vào CHATVCB.',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: Colors.black54, height: 1.45),
                  ),
                  if (auth.waitingGoogleLogin) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Hoàn tất đăng nhập trên trình duyệt vừa mở, app sẽ tự vào.',
                        style: TextStyle(color: primary, height: 1.4),
                      ),
                    ),
                  ],
                  if (auth.error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      auth.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      onPressed: googleEnabled
                          ? () => ref
                                .read(authControllerProvider.notifier)
                                .openGoogleLogin()
                          : null,
                      icon: auth.isLoading
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: primary,
                              ),
                            )
                          : const _GoogleIcon(),
                      label: Text(
                        auth.waitingGoogleLogin
                            ? 'Mở lại trang Google'
                            : 'Đăng nhập bằng Google',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: const Text(
        'G',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Color(0xFF4285F4),
          height: 1,
        ),
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.primary,
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 36,
        bottom: 40,
      ),
      child: const Column(
        children: [
          Text(
            'CHATVCB',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Đăng nhập để tiếp tục',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
