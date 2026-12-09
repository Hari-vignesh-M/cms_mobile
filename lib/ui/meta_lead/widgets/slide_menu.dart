import 'package:flutter/material.dart';

/// Controls a [SlideMenu]: open / close with a smooth left-to-right slide.
/// The shell owns the controller and puts [SlideMenu] on top of the page in
/// a Stack.
class SlideMenuController {
  SlideMenuController(TickerProvider vsync)
    : animation = AnimationController(
        vsync: vsync,
        duration: const Duration(milliseconds: 380),
        reverseDuration: const Duration(milliseconds: 300),
      );

  final AnimationController animation;

  bool get isOpen => animation.status != AnimationStatus.dismissed;

  void open() => animation.forward();
  void close() => animation.reverse();
  void dispose() => animation.dispose();
}

/// Side menu that slides in from the left over a dimmed page, with rounded
/// corners on its free (right) side. Tap the dimmed area or swipe left to
/// close.
class SlideMenu extends StatelessWidget {
  const SlideMenu({
    super.key,
    required this.controller,
    required this.child,
    this.width = 300,
    this.radius = 30,
  });

  final SlideMenuController controller;
  final Widget child;
  final double width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: controller.animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    final shape = BorderRadius.horizontal(right: Radius.circular(radius));

    return AnimatedBuilder(
      animation: curved,
      builder: (context, _) {
        if (controller.animation.status == AnimationStatus.dismissed) {
          return const SizedBox.shrink();
        }
        final t = curved.value;
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: controller.close,
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.45 * t),
                ),
              ),
            ),
            Positioned(
              left: -(1 - t) * (width + 40),
              top: 0,
              bottom: 0,
              width: width,
              child: GestureDetector(
                onHorizontalDragEnd: (d) {
                  if ((d.primaryVelocity ?? 0) < -250) controller.close();
                },
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: shape,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.22),
                        blurRadius: 30,
                        offset: const Offset(8, 0),
                      ),
                    ],
                  ),
                  // The menu sits outside the Scaffold, so it needs its own
                  // Material for ink splashes and text styles.
                  child: Material(
                    color: Colors.white,
                    borderRadius: shape,
                    clipBehavior: Clip.antiAlias,
                    child: child,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
