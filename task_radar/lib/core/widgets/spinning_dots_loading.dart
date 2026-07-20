import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:task_radar/core/theme/app_colors.dart';

class SpinningDotsLoading extends StatefulWidget {
  final double size;

  const SpinningDotsLoading({super.key, this.size = 48.0});

  @override
  State<SpinningDotsLoading> createState() => _SpinningDotsLoadingState();
}

class _SpinningDotsLoadingState extends State<SpinningDotsLoading>
    with TickerProviderStateMixin {
  static const int _dotCount = 8;

  late final AnimationController _expandController;
  late final Animation<double> _expandAnimation;
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();

    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeOutBack,
    );

    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _expandController.forward().then((_) {
      _spinController.repeat();
    });
  }

  @override
  void dispose() {
    _expandController.dispose();
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orbitRadius = widget.size / 2;
    final dotSize = widget.size / 6;

    return AnimatedBuilder(
      animation: Listenable.merge([_expandController, _spinController]),
      builder: (context, _) {
        final expand = _expandAnimation.value;
        final spin = _spinController.value * 2 * math.pi;

        return SizedBox(
          width: orbitRadius * 2 + dotSize,
          height: orbitRadius * 2 + dotSize,
          child: Stack(
            alignment: Alignment.center,
            children: List.generate(_dotCount, (i) {
              final angle = (i / _dotCount) * 2 * math.pi + spin;
              final radius = orbitRadius * expand;
              final dx = math.cos(angle) * radius;
              final dy = math.sin(angle) * radius;

              final dotOpacity = 0.4 + 0.6 * ((i + 1) / _dotCount);
              final scale = 0.6 + 0.4 * ((i + 1) / _dotCount);

              return Transform.translate(
                offset: Offset(dx, dy),
                child: Container(
                  width: dotSize * scale,
                  height: dotSize * scale,
                  decoration: BoxDecoration(
                    color: AppColors.buttonPrimary.withValues(
                      alpha: dotOpacity,
                    ),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
