import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:task_radar/core/theme/app_colors.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _slideAnimation;
  late final Animation<double> _rotationAnimation;
  late final Animation<double> _scaleAnimation;

  late final AnimationController _controller2;
  late final Animation<double> _borderRadiusAnimation;
  late final Animation<double> _scaleAnimation2;

  @override
  void initState() {
    super.initState();

    // === Fase 1: sobe, gira, expande, diminui, desrotaciona ===
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _slideAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      ),
    );

    _rotationAnimation =
        TweenSequence<double>([
          TweenSequenceItem(
            tween: Tween(
              begin: 0.0,
              end: -math.pi / 4,
            ).chain(CurveTween(curve: Curves.easeInOut)),
            weight: 31,
          ),
          TweenSequenceItem(tween: ConstantTween(-math.pi / 4), weight: 28),
          TweenSequenceItem(
            tween: Tween(
              begin: -math.pi / 4,
              end: 0.0,
            ).chain(CurveTween(curve: Curves.easeInOut)),
            weight: 41,
          ),
        ]).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.35, 1.0),
          ),
        );

    _scaleAnimation =
        TweenSequence<double>([
          TweenSequenceItem(
            tween: Tween(
              begin: 1.0,
              end: 1.9,
            ).chain(CurveTween(curve: Curves.easeOut)),
            weight: 40,
          ),
          TweenSequenceItem(
            tween: Tween(
              begin: 1.9,
              end: 0.38,
            ).chain(CurveTween(curve: Curves.easeInOut)),
            weight: 60,
          ),
        ]).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.55, 1.0),
          ),
        );

    // === Fase 2: vira círculo menor, expande, navega ===
    _controller2 = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // 0.0–0.4: borderRadius 12 → 40 (vira círculo) + diminui um pouco
    _borderRadiusAnimation = Tween<double>(begin: 12.0, end: 40.0).animate(
      CurvedAnimation(
        parent: _controller2,
        curve: const Interval(0.0, 0.4, curve: Curves.easeInOut),
      ),
    );

    // 0.0–0.4: diminui um pouco, 0.4–1.0: expande
    _scaleAnimation2 =
        TweenSequence<double>([
          TweenSequenceItem(
            tween: Tween(
              begin: 0.38,
              end: 0.3,
            ).chain(CurveTween(curve: Curves.easeInOut)),
            weight: 40,
          ),
          TweenSequenceItem(
            tween: Tween(
              begin: 0.3,
              end: 20.0,
            ).chain(CurveTween(curve: Curves.easeIn)),
            weight: 60,
          ),
        ]).animate(
          CurvedAnimation(
            parent: _controller2,
            curve: const Interval(0.0, 1.0),
          ),
        );

    // Encadear: fase 1 completa → fase 2
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller2.forward();
      }
    });

    // Fase 2 completa → navega para login
    _controller2.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        context.go('/login');
      }
    });

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _controller2.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: Center(
        child: AnimatedBuilder(
          animation: Listenable.merge([_controller, _controller2]),
          builder: (context, child) {
            // Fase 1 values
            final slideOffset = _slideAnimation.value * screenHeight;
            final rotation = _rotationAnimation.value;
            final scale = _controller2.isAnimating || _controller2.isCompleted
                ? _scaleAnimation2.value
                : _scaleAnimation.value;
            final radius = _controller2.isAnimating || _controller2.isCompleted
                ? _borderRadiusAnimation.value
                : 12.0;

            return Transform.translate(
              offset: Offset(0, slideOffset),
              child: Transform.rotate(
                angle: rotation,
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.buttonPrimary,
                      borderRadius: BorderRadius.circular(radius),
                    ),
                    alignment: Alignment.center,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
