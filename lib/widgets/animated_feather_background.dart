import 'dart:ui';
import 'package:flutter/material.dart';
import '../const/app_assets.dart';
import '../const/app_colors.dart';

/// An elegant animated feather background that creates a wind-flowing effect.
///
/// Use [enableBlur] to add a subtle blur effect for secondary screens.
/// The feather gently waves as if carried by a soft breeze.
class AnimatedFeatherBackground extends StatefulWidget {
  /// Whether to apply a blur effect to the feather (for secondary screens)
  final bool enableBlur;

  /// Opacity of the feather (0.0 - 1.0)
  final double opacity;

  // Default opacity increased for better visibility

  /// The child widget to display on top of the background
  final Widget child;

  const AnimatedFeatherBackground({
    super.key,
    this.enableBlur = false,
    this.opacity = 0.22,
    required this.child,
  });

  @override
  State<AnimatedFeatherBackground> createState() => _AnimatedFeatherBackgroundState();
}

class _AnimatedFeatherBackgroundState extends State<AnimatedFeatherBackground>
    with TickerProviderStateMixin {
  // Primary wave animation (slow, graceful sway)
  late AnimationController _primaryWaveController;
  late Animation<double> _primaryWaveAnimation;

  // Secondary wave animation (subtle, faster ripple)
  late AnimationController _secondaryWaveController;
  late Animation<double> _secondaryWaveAnimation;

  // Vertical float animation (gentle up/down drift)
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;

  // Rotation animation (subtle tilt)
  late AnimationController _rotationController;
  late Animation<double> _rotationAnimation;

  // Scale breathing animation
  late AnimationController _breatheController;
  late Animation<double> _breatheAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    // Primary wave: slow, graceful horizontal sway like warm summer breeze (10 seconds)
    _primaryWaveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    _primaryWaveAnimation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _primaryWaveController, curve: Curves.easeInOut),
    );
    _primaryWaveController.repeat(reverse: true);

    // Secondary wave: subtle secondary motion (7 seconds)
    _secondaryWaveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    );
    _secondaryWaveAnimation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _secondaryWaveController, curve: Curves.easeInOut),
    );
    _secondaryWaveController.repeat(reverse: true);

    // Vertical float: gentle up/down drift (12 seconds)
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    );
    _floatAnimation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
    _floatController.repeat(reverse: true);

    // Rotation: very subtle tilt (15 seconds)
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    );
    _rotationAnimation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _rotationController, curve: Curves.easeInOut),
    );
    _rotationController.repeat(reverse: true);

    // Breathe: subtle scale pulse (6 seconds)
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    _breatheAnimation = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _breatheController, curve: Curves.easeInOut),
    );
    _breatheController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _primaryWaveController.dispose();
    _secondaryWaveController.dispose();
    _floatController.dispose();
    _rotationController.dispose();
    _breatheController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      width: size.width,
      height: size.height,
      decoration: const BoxDecoration(gradient: AppColors.zenGradient),
      child: Stack(
        children: [
          // Animated feather background
          _buildAnimatedFeather(size),

          // Child content
          widget.child,
        ],
      ),
    );
  }

  Widget _buildAnimatedFeather(Size size) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _primaryWaveAnimation,
        _secondaryWaveAnimation,
        _floatAnimation,
        _rotationAnimation,
        _breatheAnimation,
      ]),
      builder: (context, child) {
        // Calculate wave offsets for warm summer breeze effect
        final primaryOffset = _primaryWaveAnimation.value * 35; // Max 35px horizontal sway
        final secondaryOffset = _secondaryWaveAnimation.value * 10; // Secondary motion
        final floatOffset = _floatAnimation.value * 8; // Gentle vertical drift
        final rotation = _rotationAnimation.value * 0.03; // Very subtle tilt (radians)
        final scale = _breatheAnimation.value;

        // Combine offsets for natural wind movement - emphasize horizontal
        final totalHorizontalOffset = primaryOffset + secondaryOffset;

        return Positioned.fill(
          child: widget.enableBlur
              ? ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                    child: _buildFeatherStack(
                      size,
                      totalHorizontalOffset,
                      floatOffset,
                      rotation,
                      scale,
                    ),
                  ),
                )
              : _buildFeatherStack(
                  size,
                  totalHorizontalOffset,
                  floatOffset,
                  rotation,
                  scale,
                ),
        );
      },
    );
  }

  Widget _buildFeatherStack(
    Size size,
    double horizontalOffset,
    double floatOffset,
    double rotation,
    double scale,
  ) {
    // Single large elegant feather - starting from 60% from bottom
    return Stack(
      children: [
        _buildSingleFeather(
          size: size,
          featherSize: size.width * 1.4,
          positionX: size.width * 0.05,
          positionY: size.height * 0.35,
          horizontalOffset: horizontalOffset,
          floatOffset: floatOffset,
          rotation: rotation - 0.15,
          scale: scale,
          opacity: widget.opacity,
        ),
      ],
    );
  }

  Widget _buildSingleFeather({
    required Size size,
    required double featherSize,
    required double positionX,
    required double positionY,
    required double horizontalOffset,
    required double floatOffset,
    required double rotation,
    required double scale,
    required double opacity,
  }) {
    return Positioned(
      left: positionX + horizontalOffset,
      top: positionY + floatOffset,
      child: Transform.scale(
        scale: scale,
        child: Transform.rotate(
          angle: rotation,
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Image.asset(
              AppAssets.feather,
              width: featherSize,
              height: featherSize,
              fit: BoxFit.contain,
              color: AppColors.softGold.withValues(alpha: 0.5),
              colorBlendMode: BlendMode.modulate,
            ),
          ),
        ),
      ),
    );
  }
}

/// A simpler version that can wrap any screen with the feather background
class FeatherBackgroundScaffold extends StatelessWidget {
  final Widget body;
  final bool enableBlur;
  final double featherOpacity;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;

  const FeatherBackgroundScaffold({
    super.key,
    required this.body,
    this.enableBlur = false,
    this.featherOpacity = 0.15,
    this.appBar,
    this.floatingActionButton,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: appBar,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomNavigationBar,
      body: AnimatedFeatherBackground(
        enableBlur: enableBlur,
        opacity: featherOpacity,
        child: body,
      ),
    );
  }
}
