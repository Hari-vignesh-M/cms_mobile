import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cms/routes/router_name.dart';
import 'package:cms/ui/auth/widgets/auth_widgets.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';
import 'package:cms/utils/constants/app_constant.dart';
import 'package:cms/viewModel/session_view_model/session_view_model.dart';

/// First screen after the launcher: the company logo for [duration], while
/// the saved session loads. Then home (still signed in) or login.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.duration = const Duration(seconds: 3)});

  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..forward();

  late final Animation<double> _logoFade = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0, 0.6, curve: Curves.easeOut),
  );
  late final Animation<double> _logoScale = Tween<double>(begin: 0.86, end: 1)
      .animate(
        CurvedAnimation(
          parent: _intro,
          curve: const Interval(0, 0.7, curve: Curves.easeOutBack),
        ),
      );
  late final Animation<double> _textFade = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.45, 1, curve: Curves.easeOut),
  );

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final session = context.read<SessionViewModel>();
    final results = await Future.wait([
      session.restoreSession(),
      Future<bool>.delayed(widget.duration, () => false),
    ]);
    if (!mounted) return;
    context.go(results.first ? RouterNames.home : RouterNames.login);
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final logoWidth = (width * 0.62).clamp(180.0, 300.0);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            // Soft brand-tinted rings in the corners.
            Positioned(top: -90, right: -90, child: _SoftCircle(size: 260)),
            Positioned(bottom: -110, left: -80, child: _SoftCircle(size: 280)),
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            FadeTransition(
                              opacity: _logoFade,
                              child: ScaleTransition(
                                scale: _logoScale,
                                child: Image.asset(
                                  AppLogos.full,
                                  width: logoWidth,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.medium,
                                  semanticLabel: 'NexGen Aastra',
                                ),
                              ),
                            ),
                            const SizedBox(height: 26),
                            FadeTransition(
                              opacity: _textFade,
                              child: Column(
                                children: [
                                  Text(
                                    AppConstant.appName,
                                    textAlign: TextAlign.center,
                                    style: AppTextTheme.style(
                                      size: 22,
                                      weight: FontWeight.w800,
                                      color: AppColorData.primary,
                                    ).copyWith(letterSpacing: 0.6),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Customer Management System',
                                    textAlign: TextAlign.center,
                                    style: AppTextTheme.style(
                                      size: 13.5,
                                      weight: FontWeight.w600,
                                      color: AppColorData.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: _LoadingBar(duration: widget.duration),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Thin brand bar that fills over the splash duration.
class _LoadingBar extends StatelessWidget {
  const _LoadingBar({required this.duration});
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: duration,
          builder: (context, value, _) => LinearProgressIndicator(
            value: value,
            minHeight: 4,
            backgroundColor: AppColorData.primarySoft,
            color: AppColorData.primary,
          ),
        ),
      ),
    );
  }
}

class _SoftCircle extends StatelessWidget {
  const _SoftCircle({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [
          AppColorData.primarySoft,
          AppColorData.primarySoft.withValues(alpha: 0),
        ],
      ),
    ),
  );
}
