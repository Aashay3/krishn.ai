import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../const/app_assets.dart';
import '../const/app_colors.dart';
import '../const/app_dimensions.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../models/conversation.dart';
import '../services/speech_service.dart';
import 'chat_screen_integrated.dart';
import 'contribution_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _promptController = TextEditingController();
  final SpeechService _speechService = SpeechService();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _prompt = '';
  bool _isListening = false;
  bool _speechAvailable = false;

  late AnimationController _breathingController;
  late AnimationController _cosmicController;
  late AnimationController _pulseController;
  late AnimationController _orbitalController;
  late List<AnimationController> _scrollControllers;
  late Animation<double> _breathingAnimation;
  late Animation<double> _cosmicAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _orbitalAnimation;

  // Voice overlay animations
  late AnimationController _voiceOverlayController;
  late AnimationController _petalController;
  late AnimationController _voiceRingController;
  late Animation<double> _voiceOverlayAnimation;
  late Animation<double> _petalAnimation;
  late Animation<double> _voiceRingAnimation;

  // Petal particles for voice overlay
  late List<_LotusPetal> _lotusPetals;

  final List<String> _blessings = [
    "May peace find you today",
    "Your soul seeks wisdom",
    "The divine awaits your question",
    "Speak, and Krishna listens",
    "Your journey begins with a question",
    "Wisdom flows to the seeking heart",
  ];

  String _currentBlessing = '';

  // Multiple rows of suggestions for continuous scrolling
  final List<List<Map<String, dynamic>>> _suggestionRows = [
    [
      {"text": "What is the meaning of life?", "icon": Icons.auto_awesome},
      {"text": "How to find inner peace?", "icon": Icons.self_improvement},
      {"text": "Explain Karma to me", "icon": Icons.loop},
      {"text": "What is true happiness?", "icon": Icons.favorite_border},
      {"text": "How to meditate?", "icon": Icons.spa},
    ],
    [
      {"text": "What is Dharma?", "icon": Icons.balance},
      {"text": "Why do we suffer?", "icon": Icons.psychology},
      {"text": "What is the soul?", "icon": Icons.flare},
      {"text": "How to let go of ego?", "icon": Icons.person_off},
      {"text": "What is Moksha?", "icon": Icons.wb_sunny},
    ],
    [
      {"text": "How to forgive others?", "icon": Icons.volunteer_activism},
      {"text": "What is enlightenment?", "icon": Icons.lightbulb_outline},
      {"text": "How to control my mind?", "icon": Icons.psychology_alt},
      {"text": "How to find purpose?", "icon": Icons.explore},
      {"text": "What is Bhakti?", "icon": Icons.favorite},
    ],
    [
      {"text": "How to overcome fear?", "icon": Icons.shield},
      {"text": "What is Maya?", "icon": Icons.blur_on},
      {"text": "How to be selfless?", "icon": Icons.diversity_3},
      {"text": "What is Atman?", "icon": Icons.person_outline},
      {"text": "How to find God?", "icon": Icons.all_inclusive},
    ],
    [
      {"text": "What is detachment?", "icon": Icons.link_off},
      {"text": "How to serve others?", "icon": Icons.handshake},
      {"text": "What is Yoga?", "icon": Icons.self_improvement},
      {"text": "How to find truth?", "icon": Icons.visibility},
      {"text": "What is devotion?", "icon": Icons.favorite_border},
    ],
  ];

  @override
  void initState() {
    super.initState();
    _currentBlessing = _blessings[math.Random().nextInt(_blessings.length)];
    _initSpeech();
    _initAnimations();
  }

  void _initAnimations() {
    // Breathing animation for the central orb
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _breathingAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );
    _breathingController.repeat(reverse: true);

    // Cosmic rotation for sacred geometry
    _cosmicController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    );
    _cosmicAnimation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _cosmicController, curve: Curves.linear),
    );
    _cosmicController.repeat();

    // Orbital animation for floating elements
    _orbitalController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );
    _orbitalAnimation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _orbitalController, curve: Curves.linear),
    );
    _orbitalController.repeat();

    // Pulse animation for voice button
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Create scroll controllers for each row - slower, relaxed speeds
    _scrollControllers = List.generate(_suggestionRows.length, (index) {
      final duration = Duration(seconds: 28 + (index * 4));
      return AnimationController(
        vsync: this,
        duration: duration,
      )..repeat();
    });

    // Voice overlay animations
    _voiceOverlayController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _voiceOverlayAnimation = CurvedAnimation(
      parent: _voiceOverlayController,
      curve: Curves.easeOutCubic,
    );

    // Petal falling animation - continuous loop
    _petalController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
    _petalAnimation = Tween<double>(begin: 0, end: 1).animate(_petalController);

    // Voice ring pulse animation
    _voiceRingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _voiceRingAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _voiceRingController, curve: Curves.easeOut),
    );

    // Initialize lotus petals
    _lotusPetals = [];
  }

  Future<void> _initSpeech() async {
    _speechAvailable = await _speechService.initialize();
    if (mounted) setState(() {});
  }

  void _toggleListening() async {
    if (!_speechAvailable) {
      _showSpeechNotAvailable();
      return;
    }

    HapticFeedback.mediumImpact();

    if (_isListening) {
      _closeVoiceOverlay();
    } else {
      _showVoiceOverlay();
    }
  }

  void _showVoiceOverlay() {
    final size = MediaQuery.of(context).size;
    final random = math.Random();

    // Generate lotus petals
    _lotusPetals = List.generate(
      25,
      (index) => _LotusPetal.random(random, size.width),
    );

    setState(() => _isListening = true);

    // Start animations
    _voiceOverlayController.forward();
    _petalController.repeat();
    _voiceRingController.repeat();
    _pulseController.repeat(reverse: true);

    // Start petal falling animation
    _petalController.addListener(_updatePetals);

    // Start speech recognition
    _speechService.startListening(
      onResult: (text) {
        setState(() {
          _prompt = text;
          _promptController.text = text;
          _promptController.selection = TextSelection.fromPosition(
            TextPosition(offset: text.length),
          );
        });
      },
      onListeningStateChanged: (isListening) {
        if (!isListening && mounted) {
          _closeVoiceOverlay();
          if (_prompt.length > 3) {
            Future.delayed(const Duration(milliseconds: 500), () {
              if (mounted) _navigateToChat();
            });
          }
        }
      },
    );
  }

  void _updatePetals() {
    if (!mounted || !_isListening) return;

    final size = MediaQuery.of(context).size;
    final random = math.Random();

    setState(() {
      for (final petal in _lotusPetals) {
        petal.y += petal.fallSpeed;
        petal.rotation += petal.rotationSpeed;

        // Reset petal when it goes off screen
        if (petal.y > size.height + 50) {
          petal.y = -random.nextDouble() * 100 - 50;
          petal.x = random.nextDouble() * size.width;
        }
      }
    });
  }

  void _closeVoiceOverlay() async {
    await _speechService.stopListening();

    _petalController.removeListener(_updatePetals);
    _voiceOverlayController.reverse();
    _petalController.stop();
    _voiceRingController.stop();
    _pulseController.stop();
    _pulseController.reset();

    setState(() => _isListening = false);
  }

  void _showSpeechNotAvailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Voice input is not available on this device',
          style: TextStyle(fontFamily: 'Satoshi'),
        ),
        backgroundColor: AppColors.sacredOrange.withValues(alpha: 0.9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _navigateToChat([String? customPrompt]) {
    final textToSend = customPrompt ?? _prompt;
    if (textToSend.length > 3) {
      // Clear the input field before navigation
      setState(() {
        _promptController.clear();
        _prompt = '';
      });

      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              ChatScreenIntegrated(initialPrompt: textToSend),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Please share what is on your mind',
            style: TextStyle(fontFamily: 'Satoshi'),
          ),
          backgroundColor: AppColors.sacredOrange.withValues(alpha: 0.9),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  void dispose() {
    _promptController.dispose();
    _breathingController.dispose();
    _cosmicController.dispose();
    _orbitalController.dispose();
    _pulseController.dispose();
    _voiceOverlayController.dispose();
    _petalController.dispose();
    _voiceRingController.dispose();
    for (var controller in _scrollControllers) {
      controller.dispose();
    }
    _speechService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final authProvider = context.watch<AuthProvider>();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          final shouldPop = await _showExitDialog();
          if (shouldPop == true && context.mounted) {
            SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        key: _scaffoldKey,
        endDrawer: _buildConversationDrawer(),
        body: Container(
          height: size.height,
          decoration: const BoxDecoration(gradient: AppColors.zenGradient),
          child: Stack(
            children: [
              // Animated feather background (elegant, no blur for main screen)
              _buildFeatherBackground(size),

              // Sacred geometry background
              _buildSacredGeometry(size),

              // Floating cosmic particles
              _buildCosmicParticles(size),

              // Ethereal glow layers
              _buildEtherealGlow(size),

              // Main content
              SafeArea(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      // Top bar
                      _buildTopBar(authProvider),

                      SizedBox(height: size.height * 0.02),

                      // Central divine orb with orbital rings
                      _buildDivineOrb(size),

                      const SizedBox(height: 16),

                      // Greeting and blessing
                      _buildGreetingSection(authProvider),

                      const SizedBox(height: 20),

                      // Glassmorphic input container
                      _buildInputSection(size),

                      const SizedBox(height: 16),

                      // Floating suggestion rows
                      if (_prompt.isEmpty) _buildFloatingSuggestions(size),

                      // Support button
                      _buildSupportButton(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Voice recording overlay
              if (_isListening) _buildVoiceOverlay(size),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSacredGeometry(Size size) {
    return AnimatedBuilder(
      animation: _cosmicAnimation,
      builder: (context, child) {
        return CustomPaint(
          size: size,
          painter: SacredGeometryPainter(
            rotation: _cosmicAnimation.value,
            breathe: _breathingAnimation.value,
          ),
        );
      },
    );
  }

  Widget _buildCosmicParticles(Size size) {
    return AnimatedBuilder(
      animation: _orbitalAnimation,
      builder: (context, child) {
        return Stack(
          children: List.generate(15, (index) {
            final random = math.Random(index * 42);
            final baseX = random.nextDouble() * size.width;
            final baseY = random.nextDouble() * size.height;
            final particleSize = 1.5 + random.nextDouble() * 2.5;
            final opacity = 0.15 + random.nextDouble() * 0.3;
            final orbitRadius = 20.0 + random.nextDouble() * 40;
            final speed = 0.3 + random.nextDouble() * 0.7;
            final phase = random.nextDouble() * 2 * math.pi;

            final x = baseX + math.cos(_orbitalAnimation.value * speed + phase) * orbitRadius;
            final y = baseY + math.sin(_orbitalAnimation.value * speed + phase) * orbitRadius * 0.5;

            return Positioned(
              left: x % size.width,
              top: y % size.height,
              child: Container(
                width: particleSize,
                height: particleSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.softGold.withValues(alpha: opacity),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.softGold.withValues(alpha: opacity * 0.6),
                      blurRadius: 6,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildEtherealGlow(Size size) {
    return AnimatedBuilder(
      animation: _breathingAnimation,
      builder: (context, child) {
        return Stack(
          children: [
            // Top ethereal glow
            Positioned(
              top: -size.height * 0.1,
              left: -size.width * 0.2,
              child: Container(
                width: size.width * 1.4,
                height: size.height * 0.5,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      AppColors.softGold.withValues(alpha: 0.08 * _breathingAnimation.value),
                      AppColors.krishnaGreen.withValues(alpha: 0.04 * _breathingAnimation.value),
                      Colors.transparent,
                    ],
                    radius: 0.8,
                  ),
                ),
              ),
            ),
            // Bottom subtle glow
            Positioned(
              bottom: -size.height * 0.2,
              left: -size.width * 0.1,
              child: Container(
                width: size.width * 1.2,
                height: size.height * 0.4,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      AppColors.krishnaGreen.withValues(alpha: 0.06 * _breathingAnimation.value),
                      Colors.transparent,
                    ],
                    radius: 0.9,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFeatherBackground(Size size) {
    return AnimatedBuilder(
      animation: Listenable.merge([_breathingAnimation, _cosmicAnimation]),
      builder: (context, child) {
        // Gentle rotation animation
        final subtleRotation = math.sin(_cosmicAnimation.value * 0.5) * 0.03;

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

  Widget _buildTopBar(AuthProvider authProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Profile button with glow
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.white.withValues(alpha: 0.12),
                    AppColors.white.withValues(alpha: 0.05),
                  ],
                ),
                border: Border.all(
                  color: AppColors.softGold.withValues(alpha: 0.25),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.softGold.withValues(alpha: 0.1),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Center(
                    child: Text(
                      authProvider.userName.isNotEmpty
                          ? authProvider.userName[0].toUpperCase()
                          : 'K',
                      style: TextStyle(
                        fontFamily: 'Satoshi',
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.softGold.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Subtle app name
          Text(
            'Krishna AI',
            style: TextStyle(
              fontFamily: 'Satoshi',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.white.withValues(alpha: 0.4),
              letterSpacing: 2,
            ),
          ),

          // History button
          GestureDetector(
            onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.white.withValues(alpha: 0.12),
                    AppColors.white.withValues(alpha: 0.05),
                  ],
                ),
                border: Border.all(
                  color: AppColors.softGold.withValues(alpha: 0.25),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.softGold.withValues(alpha: 0.1),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Center(
                    child: Icon(
                      Icons.history_rounded,
                      size: 20,
                      color: AppColors.softGold.withValues(alpha: 0.9),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivineOrb(Size size) {
    return AnimatedBuilder(
      animation: Listenable.merge([_breathingAnimation, _cosmicAnimation]),
      builder: (context, child) {
        return SizedBox(
          width: 180,
          height: 180,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer orbital ring
              Transform.rotate(
                angle: _cosmicAnimation.value,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.softGold.withValues(alpha: 0.1),
                      width: 1,
                    ),
                  ),
                ),
              ),

              // Middle orbital ring
              Transform.rotate(
                angle: -_cosmicAnimation.value * 0.7,
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.softGold.withValues(alpha: 0.15),
                      width: 1,
                    ),
                  ),
                ),
              ),

              // Orbital dots
              ...List.generate(3, (index) {
                final angle = _cosmicAnimation.value + (index * 2 * math.pi / 3);
                final radius = 65.0;
                return Positioned(
                  left: 90 + math.cos(angle) * radius - 3,
                  top: 90 + math.sin(angle) * radius - 3,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.softGold.withValues(alpha: 0.6),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.softGold.withValues(alpha: 0.4),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                );
              }),

              // Central breathing orb
              Transform.scale(
                scale: _breathingAnimation.value,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.white.withValues(alpha: 0.2),
                        AppColors.softGold.withValues(alpha: 0.1),
                        AppColors.krishnaGreen.withValues(alpha: 0.05),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.3, 0.6, 1.0],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.softGold.withValues(
                          alpha: 0.25 * _breathingAnimation.value,
                        ),
                        blurRadius: 35,
                        spreadRadius: 12,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.white.withValues(alpha: 0.08),
                        border: Border.all(
                          color: AppColors.softGold.withValues(alpha: 0.35),
                          width: 1.5,
                        ),
                      ),
                      child: ClipOval(
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                          child: Center(
                            child: Image.asset(
                              'assets/images/logo.png',
                              width: 38,
                              height: 38,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGreetingSection(AuthProvider authProvider) {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good Morning';
    } else if (hour < 17) {
      greeting = 'Good Afternoon';
    } else {
      greeting = 'Good Evening';
    }

    final name = authProvider.userName.isNotEmpty
        ? authProvider.userName.split(' ')[0]
        : 'Seeker';

    return Column(
      children: [
        Text(
          '$greeting, $name',
          style: const TextStyle(
            fontFamily: 'Satoshi',
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: AppColors.white,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _currentBlessing,
          style: TextStyle(
            fontFamily: 'Satoshi',
            fontSize: 13,
            color: AppColors.softGold.withValues(alpha: 0.8),
            fontStyle: FontStyle.italic,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildInputSection(Size size) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Glassmorphic input container
          Container(
            width: size.width > AppDimensions.breakpointTablet ? 500 : double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.white.withValues(alpha: 0.1),
                  AppColors.white.withValues(alpha: 0.05),
                ],
              ),
              border: Border.all(
                color: _isListening
                    ? AppColors.softGold.withValues(alpha: 0.5)
                    : AppColors.softGold.withValues(alpha: 0.15),
                width: 1,
              ),
              boxShadow: [
                if (_isListening)
                  BoxShadow(
                    color: AppColors.softGold.withValues(alpha: 0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: TextField(
                  controller: _promptController,
                  maxLines: 1,
                  onSubmitted: (_) => _navigateToChat(),
                  onChanged: (value) => setState(() => _prompt = value),
                  style: const TextStyle(
                    fontFamily: 'Satoshi',
                    fontSize: 15,
                    color: AppColors.white,
                    fontWeight: FontWeight.w400,
                  ),
                  cursorColor: AppColors.softGold,
                  decoration: InputDecoration(
                    hintText: _isListening ? 'Listening...' : 'Ask Krishna anything...',
                    hintStyle: TextStyle(
                      fontFamily: 'Satoshi',
                      fontSize: 14,
                      color: _isListening
                          ? AppColors.softGold.withValues(alpha: 0.7)
                          : AppColors.grey500,
                    ),
                    filled: true,
                    fillColor: Colors.transparent,
                    contentPadding: const EdgeInsets.only(
                      left: 22,
                      right: 8,
                      top: 16,
                      bottom: 16,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_prompt.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _promptController.clear();
                                _prompt = '';
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Icon(
                                Icons.close_rounded,
                                color: AppColors.grey400,
                                size: 20,
                              ),
                            ),
                          ),
                        GestureDetector(
                          onTap: _toggleListening,
                          child: AnimatedBuilder(
                            animation: _pulseAnimation,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _isListening ? _pulseAnimation.value : 1.0,
                                child: Container(
                                  width: 42,
                                  height: 42,
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: _isListening
                                        ? LinearGradient(
                                            colors: [
                                              AppColors.softGold,
                                              AppColors.sacredOrange,
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          )
                                        : LinearGradient(
                                            colors: [
                                              AppColors.softGold.withValues(alpha: 0.2),
                                              AppColors.softGold.withValues(alpha: 0.1),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          ),
                                  ),
                                  child: Icon(
                                    _isListening ? Icons.mic : Icons.mic_none_rounded,
                                    color: _isListening
                                        ? AppColors.white
                                        : AppColors.softGold.withValues(alpha: 0.9),
                                    size: 20,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Ask button
          if (_prompt.isNotEmpty) ...[
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => _navigateToChat(),
              child: Container(
                height: 50,
                width: 180,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.softGold,
                      AppColors.sacredOrange,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.softGold.withValues(alpha: 0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Seek Wisdom',
                      style: TextStyle(
                        fontFamily: 'Satoshi',
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                        letterSpacing: 1,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward_rounded, color: AppColors.white, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFloatingSuggestions(Size size) {
    return Column(
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Container(
                width: 16,
                height: 1,
                color: AppColors.softGold.withValues(alpha: 0.3),
              ),
              const SizedBox(width: 8),
              Text(
                'Or explore a question',
                style: TextStyle(
                  fontFamily: 'Satoshi',
                  fontSize: 11,
                  color: AppColors.grey400,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 1,
                  color: AppColors.softGold.withValues(alpha: 0.3),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // 5 floating suggestion rows with alternating directions
        // Row 1,3,5 (index 0,2,4) go right-to-left
        // Row 2,4 (index 1,3) go left-to-right
        ...List.generate(_suggestionRows.length, (index) {
          final reverseDirection = index.isEven; // 0,2,4 = right-to-left

          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: SizedBox(
              height: 40,
              child: AnimatedBuilder(
                animation: _scrollControllers[index],
                builder: (context, child) {
                  return _buildScrollingRow(
                    _suggestionRows[index],
                    _scrollControllers[index].value,
                    reverseDirection,
                    size,
                  );
                },
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildScrollingRow(
    List<Map<String, dynamic>> suggestions,
    double animationValue,
    bool reverseDirection,
    Size size,
  ) {
    // Quadruple the list for seamless looping
    final repeatedList = [
      ...suggestions,
      ...suggestions,
      ...suggestions,
      ...suggestions,
    ];
    final singleSetWidth = suggestions.length * 200.0;

    // Calculate offset based on direction
    double offset;
    if (reverseDirection) {
      // Right to left: start from right, move left
      offset = (1.0 - animationValue) * singleSetWidth;
    } else {
      // Left to right: start from left, move right
      offset = animationValue * singleSetWidth;
    }

    // Ensure offset is always positive and wraps correctly
    offset = offset % singleSetWidth;

    return ClipRect(
      child: OverflowBox(
        maxWidth: double.infinity,
        alignment: Alignment.centerLeft,
        child: Transform.translate(
          offset: Offset(-offset - singleSetWidth, 0),
          child: Row(
            children: repeatedList.map((suggestion) {
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: _buildSuggestionChip(
                  suggestion['text'] as String,
                  suggestion['icon'] as IconData,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionChip(String text, IconData icon) {
    return GestureDetector(
      onTap: () => _navigateToChat(text),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.white.withValues(alpha: 0.08),
              AppColors.white.withValues(alpha: 0.03),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.softGold.withValues(alpha: 0.12),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: AppColors.softGold.withValues(alpha: 0.7),
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                fontFamily: 'Satoshi',
                fontSize: 12,
                color: AppColors.grey300,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportButton() {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const ContributionScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.white.withValues(alpha: 0.08),
              AppColors.white.withValues(alpha: 0.03),
            ],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: AppColors.sacredOrange.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_rounded,
              size: 14,
              color: AppColors.sacredOrange.withValues(alpha: 0.9),
            ),
            const SizedBox(width: 8),
            const Text(
              'Support the Mission',
              style: TextStyle(
                fontFamily: 'Satoshi',
                fontSize: 12,
                color: AppColors.grey300,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceOverlay(Size size) {
    return AnimatedBuilder(
      animation: _voiceOverlayAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _voiceOverlayAnimation.value,
          child: Container(
            width: size.width,
            height: size.height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFF0D1B2A).withValues(alpha: 0.97),
                  const Color(0xFF1B263B).withValues(alpha: 0.98),
                  const Color(0xFF0D1B2A).withValues(alpha: 0.99),
                ],
              ),
            ),
            child: Stack(
              children: [
                // Falling lotus petals
                CustomPaint(
                  size: size,
                  painter: LotusPetalPainter(
                    petals: _lotusPetals,
                    animationValue: _petalAnimation.value,
                  ),
                ),

                // Radial glow behind the center
                Center(
                  child: AnimatedBuilder(
                    animation: _breathingAnimation,
                    builder: (context, child) {
                      return Container(
                        width: 300 * _breathingAnimation.value,
                        height: 300 * _breathingAnimation.value,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.softGold.withValues(alpha: 0.15),
                              AppColors.sacredOrange.withValues(alpha: 0.08),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Expanding rings
                Center(
                  child: AnimatedBuilder(
                    animation: _voiceRingAnimation,
                    builder: (context, child) {
                      return Stack(
                        alignment: Alignment.center,
                        children: List.generate(3, (index) {
                          final delay = index * 0.3;
                          final progress = ((_voiceRingAnimation.value + delay) % 1.0);
                          final scale = 1.0 + progress * 1.5;
                          final opacity = (1.0 - progress) * 0.4;

                          return Transform.scale(
                            scale: scale,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.softGold.withValues(alpha: opacity),
                                  width: 2,
                                ),
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ),

                // Center content
                SafeArea(
                  child: Column(
                    children: [
                      const SizedBox(height: 60),

                      // Close button
                      Align(
                        alignment: Alignment.topRight,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 24),
                          child: GestureDetector(
                            onTap: _closeVoiceOverlay,
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.white.withValues(alpha: 0.1),
                                border: Border.all(
                                  color: AppColors.white.withValues(alpha: 0.2),
                                ),
                              ),
                              child: const Icon(
                                Icons.close_rounded,
                                color: AppColors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const Spacer(),

                      // Listening indicator text
                      Text(
                        'Krishna is listening...',
                        style: TextStyle(
                          fontFamily: 'Satoshi',
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: AppColors.softGold.withValues(alpha: 0.9),
                          letterSpacing: 1,
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Central pulsing mic orb
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _pulseAnimation.value,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppColors.softGold,
                                    AppColors.sacredOrange,
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.softGold.withValues(alpha: 0.5),
                                    blurRadius: 40,
                                    spreadRadius: 10,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.mic,
                                color: AppColors.white,
                                size: 50,
                              ),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 50),

                      // Transcribed text display
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 80),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.softGold.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Text(
                            _prompt.isEmpty ? 'Speak your heart...' : _prompt,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Satoshi',
                              fontSize: 16,
                              color: _prompt.isEmpty
                                  ? AppColors.grey500
                                  : AppColors.white,
                              fontStyle: _prompt.isEmpty
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ),

                      const Spacer(),

                      // Tap to stop hint
                      Padding(
                        padding: const EdgeInsets.only(bottom: 40),
                        child: Text(
                          'Tap anywhere to stop',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 13,
                            color: AppColors.grey500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Full screen tap to close
                Positioned.fill(
                  child: GestureDetector(
                    onTap: _closeVoiceOverlay,
                    behavior: HitTestBehavior.translucent,
                    child: Container(color: Colors.transparent),
                  ),
                ),

                // Keep the center mic and text above the tap detector
                // by using IgnorePointer on specific areas
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildConversationDrawer() {
    final chatProvider = context.watch<ChatProvider>();

    return Drawer(
      backgroundColor: AppColors.midnightBlue,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.white.withValues(alpha: 0.1),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.softGold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.history_rounded,
                      color: AppColors.softGold,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Past Conversations',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                        Text(
                          'Your spiritual journey',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 12,
                            color: AppColors.grey400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: AppColors.grey400),
                  ),
                ],
              ),
            ),

            // Conversations List
            Expanded(
              child: chatProvider.conversations.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 48,
                            color: AppColors.grey600,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No past conversations',
                            style: TextStyle(
                              fontFamily: 'Satoshi',
                              fontSize: 14,
                              color: AppColors.grey500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Start seeking wisdom from Krishna',
                            style: TextStyle(
                              fontFamily: 'Satoshi',
                              fontSize: 12,
                              color: AppColors.grey600,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: chatProvider.conversations.length,
                      itemBuilder: (context, index) {
                        final conversation = chatProvider.conversations[index];
                        return _buildConversationTile(conversation, chatProvider);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConversationTile(Conversation conversation, ChatProvider chatProvider) {
    final timeAgo = _getTimeAgo(conversation.updatedAt);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: Key(conversation.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
        ),
        confirmDismiss: (direction) async {
          return await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: AppColors.grey900,
              title: const Text(
                'Delete Conversation',
                style: TextStyle(color: AppColors.white, fontFamily: 'Satoshi'),
              ),
              content: const Text(
                'This conversation will be permanently deleted.',
                style: TextStyle(color: AppColors.grey300, fontFamily: 'Satoshi'),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel', style: TextStyle(color: AppColors.grey400)),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Delete', style: TextStyle(color: AppColors.error)),
                ),
              ],
            ),
          );
        },
        onDismissed: (direction) {
          chatProvider.deleteConversation(conversation.id);
        },
        child: InkWell(
          onTap: () {
            // Switch to the conversation and navigate to chat
            chatProvider.switchToConversation(conversation.id);
            Navigator.pop(context); // Close drawer
            Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const ChatScreenIntegrated(initialPrompt: ''),
                transitionsBuilder: (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
                transitionDuration: const Duration(milliseconds: 600),
              ),
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.05),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  conversation.title,
                  style: const TextStyle(
                    fontFamily: 'Satoshi',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 12,
                      color: AppColors.grey500,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      timeAgo,
                      style: TextStyle(
                        fontFamily: 'Satoshi',
                        fontSize: 11,
                        color: AppColors.grey500,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${conversation.messageCount} messages',
                      style: TextStyle(
                        fontFamily: 'Satoshi',
                        fontSize: 11,
                        color: AppColors.grey500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  Future<bool?> _showExitDialog() async {
    return showDialog<bool>(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: AppColors.grey900.withValues(alpha: 0.95),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text(
            'Leaving so soon?',
            style: TextStyle(
              fontFamily: 'Satoshi',
              color: AppColors.white,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          content: Text(
            'May Krishna guide your path until we meet again.',
            style: TextStyle(
              fontFamily: 'Satoshi',
              color: AppColors.grey300,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.krishnaGreen, AppColors.forestGreen],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Stay',
                  style: TextStyle(
                    fontFamily: 'Satoshi',
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Leave',
                style: TextStyle(
                  fontFamily: 'Satoshi',
                  color: AppColors.grey500,
                ),
              ),
            ),
          ],
          actionsAlignment: MainAxisAlignment.center,
        ),
      ),
    );
  }
}

// Custom painter for sacred geometry background
class SacredGeometryPainter extends CustomPainter {
  final double rotation;
  final double breathe;

  SacredGeometryPainter({required this.rotation, required this.breathe});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.32);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    // Draw multiple rotating circles (flower of life inspired)
    for (int i = 0; i < 6; i++) {
      final angle = rotation + (i * math.pi / 3);
      final radius = 100.0 * breathe;
      final opacity = 0.05 + (math.sin(rotation * 2 + i) * 0.02);

      paint.color = const Color(0xFFFFD700).withValues(alpha: opacity);

      canvas.drawCircle(
        Offset(
          center.dx + math.cos(angle) * 50,
          center.dy + math.sin(angle) * 50,
        ),
        radius,
        paint,
      );
    }

    // Central circle
    paint.color = const Color(0xFFFFD700).withValues(alpha: 0.06);
    canvas.drawCircle(center, 100 * breathe, paint);

    // Outer subtle rings
    for (int i = 1; i <= 3; i++) {
      paint.color = const Color(0xFFFFD700).withValues(alpha: 0.025 / i);
      canvas.drawCircle(center, (120 + i * 70) * breathe, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SacredGeometryPainter oldDelegate) {
    return oldDelegate.rotation != rotation || oldDelegate.breathe != breathe;
  }
}

// Lotus petal particle for voice overlay
class _LotusPetal {
  double x;
  double y;
  double size;
  double rotation;
  double rotationSpeed;
  double fallSpeed;
  double swayAmplitude;
  double swaySpeed;
  double opacity;
  int colorIndex;

  _LotusPetal({
    required this.x,
    required this.y,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
    required this.fallSpeed,
    required this.swayAmplitude,
    required this.swaySpeed,
    required this.opacity,
    required this.colorIndex,
  });

  factory _LotusPetal.random(math.Random random, double maxWidth) {
    return _LotusPetal(
      x: random.nextDouble() * maxWidth,
      y: -random.nextDouble() * 200 - 50,
      size: 12 + random.nextDouble() * 18,
      rotation: random.nextDouble() * 2 * math.pi,
      rotationSpeed: (random.nextDouble() - 0.5) * 0.03,
      fallSpeed: 0.8 + random.nextDouble() * 1.2,
      swayAmplitude: 20 + random.nextDouble() * 40,
      swaySpeed: 0.5 + random.nextDouble() * 1.5,
      opacity: 0.4 + random.nextDouble() * 0.5,
      colorIndex: random.nextInt(4),
    );
  }
}

// Custom painter for lotus petals
class LotusPetalPainter extends CustomPainter {
  final List<_LotusPetal> petals;
  final double animationValue;

  LotusPetalPainter({required this.petals, required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [
      const Color(0xFFFFB6C1), // Light pink
      const Color(0xFFFF69B4), // Hot pink
      const Color(0xFFFFD700), // Gold
      const Color(0xFFFFA07A), // Light salmon
    ];

    for (final petal in petals) {
      final paint = Paint()
        ..color = colors[petal.colorIndex].withValues(alpha: petal.opacity)
        ..style = PaintingStyle.fill;

      // Calculate sway offset
      final swayOffset = math.sin(animationValue * petal.swaySpeed * 2 * math.pi) * petal.swayAmplitude;

      canvas.save();
      canvas.translate(petal.x + swayOffset, petal.y);
      canvas.rotate(petal.rotation + animationValue * petal.rotationSpeed * 2 * math.pi);

      // Draw lotus petal shape
      final path = Path();
      final petalSize = petal.size;

      // Create a petal shape
      path.moveTo(0, -petalSize);
      path.quadraticBezierTo(petalSize * 0.6, -petalSize * 0.5, petalSize * 0.5, 0);
      path.quadraticBezierTo(petalSize * 0.3, petalSize * 0.4, 0, petalSize * 0.6);
      path.quadraticBezierTo(-petalSize * 0.3, petalSize * 0.4, -petalSize * 0.5, 0);
      path.quadraticBezierTo(-petalSize * 0.6, -petalSize * 0.5, 0, -petalSize);
      path.close();

      canvas.drawPath(path, paint);

      // Add subtle glow
      final glowPaint = Paint()
        ..color = colors[petal.colorIndex].withValues(alpha: petal.opacity * 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawPath(path, glowPaint);

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant LotusPetalPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
