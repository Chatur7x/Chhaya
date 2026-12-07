import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:chaaya/ui/theme/chhaya_theme.dart';
import 'package:chaaya/ui/widgets/pressable.dart';

export 'chhaya_input.dart';

/// Clipped frosted surface; accessibility preferences use an opaque card.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final bool withShadow;
  final bool withBorder;

  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = ChhayaRadius.lg,
    this.blurSigma = 24.0,
    this.color,
    this.padding = const EdgeInsets.all(ChhayaSpacing.space4),
    this.withShadow = true,
    this.withBorder = true,
  }) : assert(blurSigma >= 0);

  @override
  Widget build(BuildContext context) {
    final palette = ChhayaPalette.of(context);
    final opaque =
        MediaQuery.highContrastOf(context) ||
        ChhayaMotion.reduced(context) ||
        blurSigma == 0;
    final radius = BorderRadius.circular(borderRadius);
    final surface = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: opaque
            ? (color ?? palette.cardSurface).withValues(alpha: 1)
            : color ?? palette.cardSurface.withValues(alpha: 0.88),
        borderRadius: radius,
        border: withBorder ? Border.all(color: palette.borderSoft) : null,
      ),
      child: child,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: withShadow ? ChhayaElevation.subtle : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: opaque
            ? surface
            : BackdropFilter(
                filter: ui.ImageFilter.blur(
                  sigmaX: blurSigma,
                  sigmaY: blurSigma,
                ),
                child: surface,
              ),
      ),
    );
  }
}

/// ChhayaCard — Solid elevated card (no blur)
/// Used for settings tiles, list items, simple containers.
class ChhayaCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Color? color;
  final Border? border;

  const ChhayaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(ChhayaSpacing.space4),
    this.radius = ChhayaRadius.lg,
    this.onTap,
    this.color,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding,
      decoration: ChhayaDecorations.elevatedCard(borderRadius: radius).copyWith(
        color: color ?? ChhayaPalette.of(context).cardSurface,
        border:
            border ??
            Border.all(
              color: ChhayaPalette.of(
                context,
              ).opaqueSeparator.withValues(alpha: 0.45),
              width: 0.7,
            ),
      ),
      child: child,
    );

    if (onTap != null) {
      return PressableScale(
        onTap: () {
          ChhayaHaptics.selection();
          onTap!();
        },
        child: card,
      );
    }
    return card;
  }
}

/// SettingsSwitch — Standardized settings switch tile
class SettingsSwitch extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const SettingsSwitch({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SwitchListTile(
      secondary: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(ChhayaRadius.xs),
        ),
        child: Icon(icon, color: iconColor, size: 18),
      ),
      title: Text(title, style: ChhayaType.of(context).bodyMedium),
      value: value,
      onChanged: (v) {
        ChhayaHaptics.selection();
        onChanged(v);
      },
      activeTrackColor: iconColor.withValues(alpha: 0.3),
      activeThumbColor: iconColor,
      inactiveTrackColor: scheme.surfaceContainerHighest,
      inactiveThumbColor: scheme.outline,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: ChhayaSpacing.space4,
        vertical: 2,
      ),
    );
  }
}
