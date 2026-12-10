import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Asset paths of the company logos.
class AppLogos {
  AppLogos._();

  /// Mark + "NexGen Aastra" wordmark.
  static const String full = 'assets/images/Aastra_logo.png';

  /// Mark only.
  static const String mark = 'assets/images/Aastra_Logo_1.png';
}

/// Light accent used for the highlighted word in the hero title.
const Color _heroAccent = Color(0xFF8BE3F5);

/// Frame shared by the login and password-recovery screens: a brand gradient
/// hero on top and a white rounded sheet that holds the form.
///
/// Everything scrolls, so nothing overflows on small phones, with large
/// font sizes or with the keyboard open.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.child,
    this.compactHero = false,
    this.onBack,
  });

  final Widget child;

  /// Short hero (logo + back button) for the recovery screens.
  final bool compactHero;
  final VoidCallback? onBack;

  static const double _sheetOverlap = 28;
  static const double maxContentWidth = 460;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AuthHero(
                  compact: compactHero,
                  onBack: onBack,
                  bottomSpace: _sheetOverlap,
                ),
                Transform.translate(
                  offset: const Offset(0, -_sheetOverlap),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(_sheetOverlap),
                      ),
                    ),
                    padding: EdgeInsets.fromLTRB(24, 30, 24, 16 + bottomInset),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: maxContentWidth,
                        ),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthHero extends StatelessWidget {
  const _AuthHero({
    required this.compact,
    required this.onBack,
    required this.bottomSpace,
  });

  final bool compact;
  final VoidCallback? onBack;
  final double bottomSpace;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.brand),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          // Decorative rings and orbs (background only, never under text
          // that could collide: they sit at the edges).
          Positioned(
            right: -70,
            top: -60,
            child: _Ring(size: 220, opacity: 0.10),
          ),
          Positioned(
            left: -60,
            bottom: -40,
            child: _Ring(size: 170, opacity: 0.08),
          ),
          Positioned(
            right: 36,
            bottom: bottomSpace + 6,
            child: const _Orb(size: 14, color: Color(0xFF34D399)),
          ),
          SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AuthScaffold.maxContentWidth + 48,
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    14,
                    24,
                    bottomSpace + (compact ? 26 : 34),
                  ),
                  child: compact ? _compact(context) : _full(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _full() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: BrandLogoBadge(),
            ),
          ),
          SizedBox(width: 12),
          FloatingIconTile(icon: Icons.insights_rounded, angle: 0.14),
        ],
      ),
      const SizedBox(height: 30),
      Text.rich(
        const TextSpan(
          text: 'Customer Management\n',
          children: [
            TextSpan(
              text: 'System',
              style: TextStyle(color: _heroAccent),
            ),
          ],
        ),
        style: AppTextTheme.style(
          size: 28,
          weight: FontWeight.w800,
          color: Colors.white,
          height: 1.15,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        'Streamline operations with smart customer tracking, lead '
        'management, communication history and insightful dashboards.',
        style: AppTextTheme.style(
          size: 13.5,
          color: Colors.white.withValues(alpha: 0.82),
          height: 1.45,
        ),
      ),
      const SizedBox(height: 18),
      const Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _PlatformPill(),
            ),
          ),
          SizedBox(width: 12),
          FloatingIconTile(icon: Icons.mail_outline_rounded, angle: -0.12),
        ],
      ),
    ],
  );

  Widget _compact(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          if (onBack != null)
            _GlassIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: 'Back',
              onTap: onBack!,
            ),
          const Spacer(),
          const FloatingIconTile(icon: Icons.shield_outlined, angle: 0.14),
        ],
      ),
      const SizedBox(height: 18),
      const BrandLogoBadge(),
      const SizedBox(height: 14),
      Text(
        'Customer Management System',
        style: AppTextTheme.style(
          size: 16,
          weight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    ],
  );
}

/// White badge with the company logo and the app name ("CMS").
class BrandLogoBadge extends StatelessWidget {
  const BrandLogoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Image.asset(
              AppLogos.full,
              height: 26,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
              semanticLabel: 'NexGen Aastra',
            ),
          ),
          Container(
            width: 1,
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: AppColorData.border,
          ),
          Text(
            'CMS',
            style: AppTextTheme.style(
              size: 14,
              weight: FontWeight.w800,
              color: AppColorData.primary,
            ).copyWith(letterSpacing: 1.6),
          ),
        ],
      ),
    );
  }
}

/// Small rotated "glass" tile with an icon, like the floating icons on the
/// web login.
class FloatingIconTile extends StatelessWidget {
  const FloatingIconTile({super.key, required this.icon, this.angle = 0});

  final IconData icon;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}

class _PlatformPill extends StatelessWidget {
  const _PlatformPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _Orb(size: 8, color: Color(0xFF34D399)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Enterprise CRM Platform',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.style(
                size: 12.5,
                weight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.14),
        shape: CircleBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.22)),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 42,
            height: 42,
            child: Icon(icon, color: Colors.white, size: 21),
          ),
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.opacity});
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: Colors.white.withValues(alpha: opacity),
        width: 1.5,
      ),
    ),
  );
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      boxShadow: [
        BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: size),
      ],
    ),
  );
}

/// Form heading: big title and a muted description.
class AuthHeading extends StatelessWidget {
  const AuthHeading({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextTheme.style(
            size: 24,
            weight: FontWeight.w800,
            color: AppColorData.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: AppTextTheme.style(
            size: 13.5,
            color: AppColorData.textSecondary,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

/// Labelled, filled text field used on the auth screens. Pass
/// [isPassword] for a field with a show / hide toggle.
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    required this.icon,
    this.isPassword = false,
    this.validator,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.onSubmitted,
    this.onChanged,
    this.focusNode,
    this.enabled = true,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool isPassword;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;
  final bool enabled;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  bool _obscure = true;

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextTheme.style(
            size: 13,
            weight: FontWeight.w700,
            color: AppColorData.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          enabled: widget.enabled,
          validator: widget.validator,
          obscureText: widget.isPassword && _obscure,
          enableSuggestions: !widget.isPassword,
          autocorrect: false,
          keyboardType: widget.isPassword
              ? TextInputType.visiblePassword
              : widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          onFieldSubmitted: widget.onSubmitted,
          onChanged: widget.onChanged,
          style: AppTextTheme.style(
            size: 14.5,
            weight: FontWeight.w600,
            color: AppColorData.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: AppTextTheme.style(
              size: 14,
              color: AppColorData.textHint,
            ),
            filled: true,
            fillColor: AppColorData.primarySoft.withValues(alpha: 0.55),
            isDense: false,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            errorMaxLines: 2,
            prefixIcon: Icon(widget.icon, size: 20),
            prefixIconColor: WidgetStateColor.resolveWith(
              (s) => s.contains(WidgetState.focused)
                  ? AppColorData.primary
                  : AppColorData.textHint,
            ),
            suffixIcon: widget.isPassword
                ? IconButton(
                    tooltip: _obscure ? 'Show password' : 'Hide password',
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                      color: AppColorData.textHint,
                    ),
                  )
                : null,
            border: _border(AppColorData.border),
            enabledBorder: _border(AppColorData.border),
            disabledBorder: _border(AppColorData.border),
            focusedBorder: _border(AppColorData.primary, 1.5),
            errorBorder: _border(AppColorData.danger),
            focusedErrorBorder: _border(AppColorData.danger, 1.5),
          ),
        ),
      ],
    );
  }
}

/// Full-width gradient button with a loading spinner. Disabled when
/// [onPressed] is null (shown in a faded brand tint, like the web).
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final radius = BorderRadius.circular(14);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: enabled || loading ? 1 : 0.45,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppGradients.primary,
          borderRadius: radius,
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: AppColorData.primary.withValues(alpha: 0.30),
                    blurRadius: 16,
                    offset: const Offset(0, 7),
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: radius,
            onTap: enabled ? onPressed : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 54),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: loading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          label,
                          textAlign: TextAlign.center,
                          style: AppTextTheme.style(
                            size: 15.5,
                            weight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Red inline message for a failed login / OTP / reset. Animates in and out.
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: text == null || text.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColorData.danger.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColorData.danger.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColorData.danger,
                      size: 19,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        text,
                        style: AppTextTheme.style(
                          size: 13,
                          weight: FontWeight.w600,
                          color: AppColorData.danger,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Brand-coloured text link ("Forgot Password?", "Back to Login").
class AuthTextLink extends StatelessWidget {
  const AuthTextLink({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null ? AppColorData.textHint : AppColorData.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 17, color: color),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                style: AppTextTheme.style(
                  size: 13.5,
                  weight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
