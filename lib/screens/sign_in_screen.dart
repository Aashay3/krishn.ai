import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../const/app_assets.dart';
import '../const/app_colors.dart';
import '../providers/auth_provider.dart';
import 'home_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with TickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  late AnimationController _breathingController;
  late AnimationController _floatingController;
  late AnimationController _fadeController;
  late Animation<double> _breathingAnimation;
  late Animation<double> _floatingAnimation;
  late Animation<double> _fadeAnimation;

  final List<String> _wisdomQuotes = [
    "The soul is neither born, nor does it die.",
    "You have the right to work, but never to the fruit of work.",
    "When meditation is mastered, the mind is unwavering like the flame of a lamp in a windless place.",
    "Change is the law of the universe.",
    "The mind is restless and difficult to restrain, but it is subdued by practice.",
    "There is neither this world, nor the world beyond. nor happiness for the one who doubts.",
  ];

  String _currentQuote = '';
  int _quoteIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentQuote = _wisdomQuotes[0];

    // Breathing animation for the divine light
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _breathingAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );
    _breathingController.repeat(reverse: true);

    // Floating animation for particles
    _floatingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    _floatingAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _floatingController, curve: Curves.linear),
    );
    _floatingController.repeat();

    // Fade animation for quote transition
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );
    _fadeController.forward();

    // Cycle through quotes
    _startQuoteCycle();
  }

  void _startQuoteCycle() {
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted) {
        _fadeController.reverse().then((_) {
          setState(() {
            _quoteIndex = (_quoteIndex + 1) % _wisdomQuotes.length;
            _currentQuote = _wisdomQuotes[_quoteIndex];
          });
          _fadeController.forward();
        });
        _startQuoteCycle();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breathingController.dispose();
    _floatingController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Please enter your name to begin your journey',
            style: TextStyle(fontFamily: 'Satoshi'),
          ),
          backgroundColor: AppColors.sacredOrange.withValues(alpha: 0.9),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final authProvider = context.read<AuthProvider>();
    await authProvider.signIn(name: name);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        height: size.height,
        decoration: const BoxDecoration(gradient: AppColors.zenGradient),
        child: Stack(
          children: [
            // Animated feather background
            _buildFeatherBackground(size),

            // Animated particles/stars background
            ...List.generate(20, (index) => _buildFloatingParticle(index, size)),

            // Divine light glow at center-top
            Positioned(
              top: size.height * 0.08,
              left: 0,
              right: 0,
              child: AnimatedBuilder(
                animation: _breathingAnimation,
                builder: (context, child) {
                  return Container(
                    height: 300,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          AppColors.softGold.withValues(
                            alpha: 0.15 * _breathingAnimation.value,
                          ),
                          AppColors.krishnaGreen.withValues(
                            alpha: 0.08 * _breathingAnimation.value,
                          ),
                          Colors.transparent,
                        ],
                        radius: 0.8,
                      ),
                    ),
                  );
                },
              ),
            ),

            // Main content
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      SizedBox(height: size.height * 0.08),

                      // Logo with divine glow
                      _buildLogo(),

                      const SizedBox(height: 24),

                      // App name
                      const Text(
                        'krishn.ai',
                        style: TextStyle(
                          fontFamily: 'Satoshi',
                          fontSize: 36,
                          fontWeight: FontWeight.w300,
                          color: AppColors.white,
                          letterSpacing: 6,
                        ),
                      ),

                      const SizedBox(height: 48),

                      // Wisdom quote with fade animation
                      _buildWisdomQuote(),

                      const SizedBox(height: 60),

                      // Welcome text
                      Text(
                        'Begin Your Journey',
                        style: TextStyle(
                          fontFamily: 'Satoshi',
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                          color: AppColors.white.withValues(alpha: 0.9),
                          letterSpacing: 1,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'What shall Krishna call you?',
                        style: TextStyle(
                          fontFamily: 'Satoshi',
                          fontSize: 14,
                          color: AppColors.grey400,
                          letterSpacing: 0.5,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Name input field
                      _buildNameInput(),

                      const SizedBox(height: 32),

                      // Enter button
                      _buildEnterButton(),

                      const SizedBox(height: 48),

                      // Bottom mantra
                      _buildMantra(),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingParticle(int index, Size size) {
    final random = math.Random(index);
    final startX = random.nextDouble() * size.width;
    final startY = random.nextDouble() * size.height;
    final particleSize = 2.0 + random.nextDouble() * 3;
    final opacity = 0.2 + random.nextDouble() * 0.4;

    return AnimatedBuilder(
      animation: _floatingAnimation,
      builder: (context, child) {
        final offset = _floatingAnimation.value * 100;
        final y = (startY - offset) % size.height;

        return Positioned(
          left: startX + math.sin(_floatingAnimation.value * 2 * math.pi + index) * 20,
          top: y,
          child: Container(
            width: particleSize,
            height: particleSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.softGold.withValues(alpha: opacity),
              boxShadow: [
                BoxShadow(
                  color: AppColors.softGold.withValues(alpha: opacity * 0.5),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLogo() {
    return AnimatedBuilder(
      animation: _breathingAnimation,
      builder: (context, child) {
        return Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.white.withValues(alpha: 0.08),
            boxShadow: [
              BoxShadow(
                color: AppColors.softGold.withValues(
                  alpha: 0.3 * _breathingAnimation.value,
                ),
                blurRadius: 40 * _breathingAnimation.value,
                spreadRadius: 10 * _breathingAnimation.value,
              ),
              BoxShadow(
                color: AppColors.krishnaGreen.withValues(
                  alpha: 0.2 * _breathingAnimation.value,
                ),
                blurRadius: 60 * _breathingAnimation.value,
                spreadRadius: 20 * _breathingAnimation.value,
              ),
            ],
          ),
          child: Center(
            child: Image.asset(
              'assets/images/logo.png',
              width: 70,
              height: 70,
              fit: BoxFit.contain,
            ),
          ),
        );
      },
    );
  }

  Widget _buildWisdomQuote() {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.softGold.withValues(alpha: 0.1),
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.format_quote_rounded,
                  color: AppColors.softGold.withValues(alpha: 0.6),
                  size: 28,
                ),
                const SizedBox(height: 12),
                Text(
                  _currentQuote,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Satoshi',
                    fontSize: 16,
                    fontStyle: FontStyle.italic,
                    color: AppColors.grey300,
                    height: 1.6,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '- Bhagavad Gita',
                  style: TextStyle(
                    fontFamily: 'Satoshi',
                    fontSize: 12,
                    color: AppColors.softGold.withValues(alpha: 0.7),
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNameInput() {
    return TextField(
      controller: _nameController,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontFamily: 'Satoshi',
        fontSize: 18,
        color: AppColors.white,
        fontWeight: FontWeight.w500,
        letterSpacing: 1,
      ),
      cursorColor: AppColors.softGold,
      decoration: InputDecoration(
        hintText: 'Enter your name',
        hintStyle: TextStyle(
          fontFamily: 'Satoshi',
          fontSize: 16,
          color: AppColors.grey500,
          letterSpacing: 0.5,
        ),
        filled: true,
        fillColor: AppColors.white.withValues(alpha: 0.05),
        contentPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: BorderSide(
            color: AppColors.softGold.withValues(alpha: 0.3),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: BorderSide(
            color: AppColors.softGold.withValues(alpha: 0.2),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: BorderSide(
            color: AppColors.softGold.withValues(alpha: 0.6),
            width: 1.5,
          ),
        ),
      ),
      onSubmitted: (_) => _signIn(),
    );
  }

  Widget _buildEnterButton() {
    return GestureDetector(
      onTap: _signIn,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.softGold.withValues(alpha: 0.8),
              AppColors.sacredOrange.withValues(alpha: 0.9),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: AppColors.softGold.withValues(alpha: 0.3),
              blurRadius: 20,
              spreadRadius: 0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text(
              'Begin',
              style: TextStyle(
                fontFamily: 'Satoshi',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
                letterSpacing: 2,
              ),
            ),
            SizedBox(width: 12),
            Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.white,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMantra() {
    return Column(
      children: [
        Text(
          'Om Namo Bhagavate Vasudevaya',
          style: TextStyle(
            fontFamily: 'Satoshi',
            fontSize: 13,
            color: AppColors.softGold.withValues(alpha: 0.6),
            letterSpacing: 2,
            fontWeight: FontWeight.w300,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildDot(),
            const SizedBox(width: 8),
            _buildDot(),
            const SizedBox(width: 8),
            _buildDot(),
          ],
        ),
      ],
    );
  }

  Widget _buildDot() {
    return Container(
      width: 4,
      height: 4,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.softGold.withValues(alpha: 0.4),
      ),
    );
  }

  Widget _buildFeatherBackground(Size size) {
    return AnimatedBuilder(
      animation: Listenable.merge([_breathingAnimation, _floatingAnimation]),
      builder: (context, child) {
        // Gentle rotation animation
        final subtleRotation = math.sin(_floatingAnimation.value * 2 * math.pi * 0.5) * 0.03;

        final featherSize = size.width * 1.8;
        final centerX = (size.width - featherSize) / 2;
        // Position feather at bottom with 30% extending below screen
        final topPosition = size.height - (featherSize * 0.7);

        return SizedBox(
          width: size.width,
          height: size.height,
          child: ClipRect(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: centerX,
                  top: topPosition,
                  child: Transform.rotate(
                    angle: subtleRotation,
                    // Rotate around the clip line (70% down) for seamless effect
                    alignment: const Alignment(0, 0.4),
                    child: Transform.scale(
                      scale: 0.98 + (_breathingAnimation.value * 0.04),
                      alignment: const Alignment(0, 0.4),
                      child: Opacity(
                        opacity: 0.25,
                        child: Image.asset(
                          AppAssets.feather,
                          width: featherSize,
                          height: featherSize,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
