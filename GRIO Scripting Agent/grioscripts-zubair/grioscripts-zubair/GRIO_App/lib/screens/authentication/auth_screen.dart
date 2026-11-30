import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/grio_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../routing/app_router.dart';
import '../../widgets/grio_brand_mark.dart';
import '../../widgets/inline_notice_banner.dart';

/// Authentication / Sign-In & Registration screen supporting:
/// 1. Real Google OAuth & GitHub OAuth via `/api/auth/mobile/start` -> `grio://auth/callback`
/// 2. Backend Workspace Dev Session (`dev-user-001`) fallback
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _nameController = TextEditingController(text: 'Developer User');
  final _emailController = TextEditingController(text: 'dev@grio.local');
  bool _isRegisterMode = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submitDevSession() async {
    await ref.read(authProvider.notifier).signInWithDevSession(
          name: _nameController.text,
          email: _emailController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    final auth = ref.watch(authProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: grio.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: grio.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: grio.borderSubtle),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const GrioBrandMark(size: 44, borderRadius: 12),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isRegisterMode
                                    ? 'Create GRIO Workspace'
                                    : 'Sign in to GRIO',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: grio.textPrimary,
                                ),
                              ),
                              Text(
                                '14-Network Anti-Slop Distribution Studio',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: grio.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (auth.oauthPendingProvider != null) ...[
                      InlineNoticeBanner(
                        message:
                            'Waiting for ${auth.oauthPendingProvider == 'google' ? 'Google' : 'GitHub'} OAuth callback from ${settings.apiBaseUrl}...',
                        tone: NoticeTone.info,
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (auth.errorMessage != null) ...[
                      InlineNoticeBanner(
                        message: auth.errorMessage!,
                        tone: NoticeTone.danger,
                      ),
                      const SizedBox(height: 16),
                    ],
                    OutlinedButton.icon(
                      onPressed: auth.isLoading
                          ? null
                          : () => ref
                              .read(authProvider.notifier)
                              .startOAuth('google'),
                      icon: const Icon(Icons.g_mobiledata_rounded, size: 22),
                      label: const Text('Continue with Google OAuth'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: auth.isLoading
                          ? null
                          : () => ref
                              .read(authProvider.notifier)
                              .startOAuth('github'),
                      icon: const Icon(Icons.code_rounded, size: 18),
                      label: const Text('Continue with GitHub OAuth'),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(child: Divider(color: grio.borderSubtle)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'BACKEND WORKSPACE SESSION',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                              color: grio.textTertiary,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: grio.borderSubtle)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Display Name',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: grio.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _nameController,
                      style: TextStyle(fontSize: 13, color: grio.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'Developer User',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Workspace Email',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: grio.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: TextStyle(fontSize: 13, color: grio.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'dev@grio.local',
                      ),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: auth.isLoading ? null : _submitDevSession,
                      icon: auth.isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.bolt_rounded, size: 18),
                      label: Text(
                        _isRegisterMode
                            ? 'Register & Launch Studio'
                            : 'Continue with Workspace Session',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        TextButton(
                          onPressed: () => setState(
                            () => _isRegisterMode = !_isRegisterMode,
                          ),
                          child: Text(
                            _isRegisterMode
                                ? 'Already have a workspace? Sign in'
                                : 'New here? Register workspace',
                            style: TextStyle(
                              fontSize: 12,
                              color: grio.accentBlue,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => context.push(AppRoutes.settings),
                          icon: Icon(
                            Icons.settings_outlined,
                            size: 15,
                            color: grio.textSecondary,
                          ),
                          label: Text(
                            'API URL',
                            style: TextStyle(
                              fontSize: 12,
                              color: grio.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
