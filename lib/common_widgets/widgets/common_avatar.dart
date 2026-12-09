import 'package:flutter/material.dart';
import 'package:cms/utils/commonFunctions/common_functions.dart';
import 'package:cms/utils/components/color/app_color.dart';
import 'package:cms/utils/components/theme/textstyle.dart';

/// Initials avatar; the colour is derived from the name so it is stable.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({super.key, required this.name, this.size = 40});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = AppColorData
        .chartPalette[name.hashCode.abs() % AppColorData.chartPalette.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
      ),
      child: Text(
        AppFormat.initials(name),
        style: AppTextTheme.style(
          size: size * 0.36,
          weight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}
