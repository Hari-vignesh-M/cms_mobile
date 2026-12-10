import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Six (or [length]) OTP boxes backed by one invisible text field, so typing,
/// backspace, paste and SMS autofill all work like a normal input.
class OtpInput extends StatelessWidget {
  const OtpInput({
    super.key,
    required this.controller,
    required this.focusNode,
    this.length = 6,
    this.onCompleted,
    this.hasError = false,
    this.enabled = true,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final int length;
  final ValueChanged<String>? onCompleted;
  final bool hasError;
  final bool enabled;

  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final box = ((constraints.maxWidth - _gap * (length - 1)) / length)
            .clamp(32.0, 54.0);
        final height = (box * 1.15).clamp(44.0, 60.0);
        return SizedBox(
          height: height,
          child: Stack(
            children: [
              ListenableBuilder(
                listenable: Listenable.merge([controller, focusNode]),
                builder: (context, _) {
                  final text = controller.text;
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < length; i++) ...[
                        if (i > 0) const SizedBox(width: _gap),
                        _box(
                          width: box,
                          height: height,
                          digit: i < text.length ? text[i] : '',
                          active:
                              focusNode.hasFocus &&
                              (i == text.length ||
                                  (i == length - 1 && text.length == length)),
                        ),
                      ],
                    ],
                  );
                },
              ),
              // The real input: invisible, on top, so a tap anywhere on the
              // boxes focuses it.
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    enabled: enabled,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    maxLength: length,
                    showCursor: false,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      filled: false,
                    ),
                    onChanged: (v) {
                      if (v.length == length) onCompleted?.call(v);
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _box({
    required double width,
    required double height,
    required String digit,
    required bool active,
  }) {
    final borderColor = hasError
        ? AppColorData.danger
        : active
        ? AppColorData.primary
        : digit.isNotEmpty
        ? AppColorData.primary.withValues(alpha: 0.45)
        : AppColorData.border;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: digit.isNotEmpty || active
            ? Colors.white
            : AppColorData.primarySoft.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: active ? 1.6 : 1),
        boxShadow: active
            ? [
                BoxShadow(
                  color: AppColorData.primary.withValues(alpha: 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          digit,
          style: AppTextTheme.style(
            size: 22,
            weight: FontWeight.w800,
            color: AppColorData.textPrimary,
          ),
        ),
      ),
    );
  }
}
