import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/grio_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/grio_brand_mark.dart';

/// Branded Splash Screen with subtle scale/fade entrance initializing
/// secure storage preferences and auth session.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..forward();
    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );
    _scaleAnimation = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutBack,
      ),
    );
    Future.microtask(_bootstrap);
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    await ref.read(settingsProvider.notifier).load();
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;
    await ref.read(authProvider.notifier).initialize();
  }

  @override
  Widget build(BuildContext context) {
    final grio = context.grio;
    return Scaffold(
      backgroundColor: grio.canvas,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GrioBrandMark(size: 84, borderRadius: 22),
                  const SizedBox(height: 20),
                  Text(
                    'GRIO',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      color: grio.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Platform-Native Anti-Slop Content Engine',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: grio.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: 26,
                    height: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: grio.accentBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
