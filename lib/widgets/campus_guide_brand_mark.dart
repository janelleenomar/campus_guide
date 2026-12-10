import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class CampusGuideBrandMark extends StatelessWidget {
  final double size;
  final bool showWordmark;
  final bool light;

  const CampusGuideBrandMark({
    super.key,
    this.size = 56,
    this.showWordmark = false,
    this.light = false,
  });

  @override
  Widget build(BuildContext context) {
    final foreground = light ? Colors.white : AppColors.darkGreen;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: light
                ? Colors.white.withOpacity(0.12)
                : AppColors.lightGreen,
            borderRadius: BorderRadius.circular(size * .28),
            border: Border.all(
              color: light ? Colors.white24 : AppColors.border,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.account_balance_outlined,
                size: size * .58,
                color: foreground,
              ),
              Positioned(
                right: size * .12,
                top: size * .10,
                child: Icon(
                  Icons.location_on,
                  size: size * .32,
                  color: AppColors.accentGold,
                ),
              ),
            ],
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: 12),
          Text(
            'CampusGuide',
            style: TextStyle(
              color: foreground,
              fontSize: size * .38,
              fontWeight: FontWeight.w800,
              letterSpacing: -.5,
            ),
          ),
        ],
      ],
    );
  }
}
