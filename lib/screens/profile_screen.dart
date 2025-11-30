import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../const/app_assets.dart';
import '../const/app_colors.dart';
import '../const/app_dimensions.dart';
import '../providers/auth_provider.dart';
import 'contribution_screen.dart';
import 'sign_in_screen.dart';
import 'settings/theme_settings_screen.dart';
import 'settings/notifications_settings_screen.dart';
import 'settings/chat_history_screen.dart';
import 'settings/edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _breatheController;
  late Animation<double> _waveAnimation;
  late Animation<double> _breatheAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    _waveAnimation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.linear),
    );
    _waveController.repeat();

    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    _breatheAnimation = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _breatheController, curve: Curves.easeInOut),
    );
    _breatheController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _waveController.dispose();
    _breatheController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > AppDimensions.breakpointTablet;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Profile',
          style: TextStyle(
            fontFamily: 'Satoshi',
            color: AppColors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        height: size.height,
        decoration: const BoxDecoration(gradient: AppColors.zenGradient),
        child: Stack(
          children: [
            // Animated feather background with blur
            _buildBlurredFeatherBackground(size),

            // Abstract Background Elements
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.indigo.withValues(alpha: 0.2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.indigo.withValues(alpha: 0.2),
                      blurRadius: 100,
                      spreadRadius: 50,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: -50,
              left: -50,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.deepPurple.withValues(alpha: 0.2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepPurple.withValues(alpha: 0.2),
                      blurRadius: 80,
                      spreadRadius: 40,
                    ),
                  ],
                ),
              ),
            ),

            // Main Content
            SafeArea(
              child: SingleChildScrollView(
                padding: AppDimensions.paddingScreen,
                child: Center(
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: isDesktop ? 600 : double.infinity,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        AppDimensions.verticalSpaceLarge,

                        // User Header
                        _buildUserHeader(context),

                        AppDimensions.verticalSpaceXLarge,

                        // Statistics Card
                        _buildStatisticsCard(),

                        AppDimensions.verticalSpaceLarge,

                        // Settings Title
                        _buildSectionTitle('Settings & Preferences'),
                        AppDimensions.verticalSpaceMedium,

                        // Settings Options
                        _buildSettingItem(
                          icon: Icons.palette_rounded,
                          title: 'Theme',
                          subtitle: 'Dark Mode',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ThemeSettingsScreen(),
                              ),
                            );
                          },
                        ),

                        AppDimensions.verticalSpaceSmall,

                        _buildSettingItem(
                          icon: Icons.notifications_rounded,
                          title: 'Notifications',
                          subtitle: 'Manage your notifications',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const NotificationsSettingsScreen(),
                              ),
                            );
                          },
                        ),

                        AppDimensions.verticalSpaceLarge,

                        // Other Options Title
                        _buildSectionTitle('More'),
                        AppDimensions.verticalSpaceMedium,

                        _buildSettingItem(
                          icon: Icons.history_rounded,
                          title: 'Chat History',
                          subtitle: 'View past conversations',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ChatHistoryScreen(),
                              ),
                            );
                          },
                        ),

                        AppDimensions.verticalSpaceSmall,

                        _buildSettingItem(
                          icon: Icons.favorite_rounded,
                          title: 'Support Us',
                          subtitle: 'Help keep Krishna AI free',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ContributionScreen(),
                              ),
                            );
                          },
                        ),

                        AppDimensions.verticalSpaceSmall,

                        _buildSettingItem(
                          icon: Icons.info_rounded,
                          title: 'About',
                          subtitle: 'Version 1.0.0 (Beta)',
                          onTap: () {
                            _showAboutDialog(context);
                          },
                        ),

                        AppDimensions.verticalSpaceXLarge,

                        // Action Buttons
                        _buildActionButton(
                          context,
                          label: 'Edit Profile',
                          icon: Icons.edit_rounded,
                          isPrimary: true,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const EditProfileScreen(),
                              ),
                            );
                          },
                        ),

                        AppDimensions.verticalSpaceMedium,

                        _buildActionButton(
                          context,
                          label: 'Logout',
                          icon: Icons.logout_rounded,
                          isPrimary: false,
                          onTap: () {
                            _showLogoutDialog(context);
                          },
                        ),

                        AppDimensions.verticalSpaceXLarge,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserHeader(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    return Column(
      children: [
        // Avatar
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.primaryGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.krishnaGreen.withValues(alpha: 0.3),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Center(
            child: Text(
              authProvider.userName.isNotEmpty
                  ? authProvider.userName[0].toUpperCase()
                  : 'K',
              style: const TextStyle(
                fontFamily: 'Satoshi',
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),
          ),
        ),

        AppDimensions.verticalSpaceMedium,

        // Name
        Text(
          authProvider.userName.isNotEmpty
              ? authProvider.userName
              : 'Krishna Devotee',
          style: const TextStyle(
            fontFamily: 'Satoshi',
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),

        const SizedBox(height: 8),

        // Subtitle
        Text(
          authProvider.spiritualName.isNotEmpty
              ? authProvider.spiritualName
              : 'Seeker of Wisdom',
          style: const TextStyle(
            fontFamily: 'Satoshi',
            fontSize: 14,
            color: AppColors.grey400,
          ),
        ),
      ],
    );
  }

  Widget _buildStatisticsCard() {
    return Container(
      padding: AppDimensions.paddingLarge,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.05),
        borderRadius: AppDimensions.borderRadiusLarge,
        border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Chats', '42'),
          _buildVerticalDivider(),
          _buildStatItem('Questions', '128'),
          _buildVerticalDivider(),
          _buildStatItem('Days', '7'),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Satoshi',
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppColors.krishnaGreen,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Satoshi',
            fontSize: 12,
            color: AppColors.grey400,
          ),
        ),
      ],
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      height: 40,
      width: 1,
      color: AppColors.white.withValues(alpha: 0.1),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Satoshi',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.krishnaGreen,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.borderRadiusMedium,
      child: Container(
        padding: AppDimensions.paddingMedium,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.05),
          borderRadius: AppDimensions.borderRadiusMedium,
          border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.krishnaGreen.withValues(alpha: 0.1),
                borderRadius: AppDimensions.borderRadiusMedium,
              ),
              child: Icon(icon, color: AppColors.krishnaGreen, size: 24),
            ),
            AppDimensions.horizontalSpaceMedium,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Satoshi',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Satoshi',
                      fontSize: 12,
                      color: AppColors.grey400,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppColors.grey600,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: isPrimary ? AppColors.primaryGradient : null,
          color: isPrimary ? null : AppColors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isPrimary
                ? Colors.transparent
                : AppColors.white.withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppColors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Satoshi',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.grey900,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Leaving Krishna?',
          style: TextStyle(
            fontFamily: 'Satoshi',
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        content: const Text(
          'Are you sure you want to sign out? Your chat history will be cleared.',
          style: TextStyle(fontFamily: 'Satoshi', color: AppColors.grey300),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Stay',
              style: TextStyle(
                fontFamily: 'Satoshi',
                color: AppColors.krishnaGreen,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final authProvider = context.read<AuthProvider>();
              await authProvider.signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const SignInScreen()),
                  (route) => false,
                );
              }
            },
            child: const Text(
              'Sign Out',
              style: TextStyle(
                fontFamily: 'Satoshi',
                color: AppColors.sacredOrange,
              ),
            ),
          ),
        ],
        actionsAlignment: MainAxisAlignment.center,
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.grey900,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'About Krishna AI',
          style: TextStyle(
            fontFamily: 'Satoshi',
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Version 1.0.0 (Beta)',
              style: TextStyle(
                fontFamily: 'Satoshi',
                color: AppColors.grey400,
                fontSize: 14,
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Your spiritual companion for life\'s questions.',
              style: TextStyle(fontFamily: 'Satoshi', color: AppColors.grey300),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 16),
            Text(
              '© 2025 Krishna AI',
              style: TextStyle(
                fontFamily: 'Satoshi',
                color: AppColors.grey500,
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(
                fontFamily: 'Satoshi',
                color: AppColors.krishnaGreen,
              ),
            ),
          ),
        ],
        actionsAlignment: MainAxisAlignment.center,
      ),
    );
  }

  Widget _buildBlurredFeatherBackground(Size size) {
    return AnimatedBuilder(
      animation: Listenable.merge([_waveAnimation, _breatheAnimation]),
      builder: (context, child) {
        // Gentle left-to-right swaying like a warm summer breeze
        final horizontalSway = math.sin(_waveAnimation.value * 0.8) * 35;
        final gentleFloat = math.sin(_waveAnimation.value * 0.3) * 8;
        final subtleRotation = math.sin(_waveAnimation.value * 0.5) * 0.03;

        return ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
            child: Stack(
              children: [
                // Single large elegant feather - starting from 60% from bottom, with blur
                Positioned(
                  left: size.width * 0.05 + horizontalSway,
                  top: size.height * 0.35 + gentleFloat,
                  child: Transform.scale(
                    scale: 0.98 + (_breatheAnimation.value * 0.04),
                    child: Transform.rotate(
                      angle: subtleRotation - 0.15,
                      child: Opacity(
                        opacity: 0.18,
                        child: Image.asset(
                          AppAssets.feather,
                          width: size.width * 1.4,
                          height: size.width * 1.4,
                          fit: BoxFit.contain,
                          color: AppColors.softGold.withValues(alpha: 0.45),
                          colorBlendMode: BlendMode.modulate,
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
