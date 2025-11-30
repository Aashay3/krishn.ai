import 'package:flutter/material.dart';
import '../../const/app_colors.dart';
import '../../const/app_dimensions.dart';

class ThemeSettingsScreen extends StatefulWidget {
  const ThemeSettingsScreen({super.key});

  @override
  State<ThemeSettingsScreen> createState() => _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends State<ThemeSettingsScreen> {
  bool _isDarkMode = true; // Currently set to dark mode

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
          'Theme Settings',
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppDimensions.verticalSpaceLarge,

                        const Text(
                          'Choose Your Theme',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Select a theme that suits your preference',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 14,
                            color: AppColors.grey400,
                          ),
                        ),

                        AppDimensions.verticalSpaceLarge,

                        // Dark Theme Option
                        _buildThemeOption(
                          title: 'Dark Mode',
                          subtitle: 'Easy on the eyes in low light',
                          icon: Icons.dark_mode_rounded,
                          isSelected: _isDarkMode,
                          onTap: () {
                            setState(() {
                              _isDarkMode = true;
                            });
                            _showSavedFeedback();
                          },
                        ),

                        AppDimensions.verticalSpaceMedium,

                        // Light Theme Option
                        _buildThemeOption(
                          title: 'Light Mode',
                          subtitle: 'Bright and clean interface',
                          icon: Icons.light_mode_rounded,
                          isSelected: !_isDarkMode,
                          onTap: () {
                            setState(() {
                              _isDarkMode = false;
                            });
                            _showSavedFeedback();
                          },
                        ),

                        AppDimensions.verticalSpaceXLarge,

                        // Preview Section
                        const Text(
                          'Preview',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.krishnaGreen,
                            letterSpacing: 0.5,
                          ),
                        ),

                        AppDimensions.verticalSpaceMedium,

                        _buildPreviewCard(),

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

  Widget _buildThemeOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.borderRadiusMedium,
      child: Container(
        padding: AppDimensions.paddingMedium,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.krishnaGreen.withValues(alpha: 0.15)
              : AppColors.white.withValues(alpha: 0.05),
          borderRadius: AppDimensions.borderRadiusMedium,
          border: Border.all(
            color: isSelected
                ? AppColors.krishnaGreen
                : AppColors.white.withValues(alpha: 0.1),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.krishnaGreen.withValues(alpha: 0.2)
                    : AppColors.krishnaGreen.withValues(alpha: 0.1),
                borderRadius: AppDimensions.borderRadiusMedium,
              ),
              child: Icon(
                icon,
                color: isSelected ? AppColors.krishnaGreen : AppColors.grey400,
                size: 28,
              ),
            ),
            AppDimensions.horizontalSpaceMedium,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Satoshi',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.white : AppColors.grey300,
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
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.krishnaGreen,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewCard() {
    return Container(
      padding: AppDimensions.paddingLarge,
      decoration: BoxDecoration(
        color: _isDarkMode
            ? AppColors.white.withValues(alpha: 0.05)
            : AppColors.white.withValues(alpha: 0.9),
        borderRadius: AppDimensions.borderRadiusLarge,
        border: Border.all(
          color: _isDarkMode
              ? AppColors.white.withValues(alpha: 0.1)
              : AppColors.grey200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: AppColors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Krishna AI',
                      style: TextStyle(
                        fontFamily: 'Satoshi',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _isDarkMode
                            ? AppColors.white
                            : AppColors.grey900,
                      ),
                    ),
                    Text(
                      'Your spiritual guide',
                      style: TextStyle(
                        fontFamily: 'Satoshi',
                        fontSize: 12,
                        color: _isDarkMode
                            ? AppColors.grey400
                            : AppColors.grey600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'This is how your app will look in ${_isDarkMode ? 'Dark' : 'Light'} mode. The interface will be ${_isDarkMode ? 'easy on your eyes in low light' : 'bright and clear'}.',
            style: TextStyle(
              fontFamily: 'Satoshi',
              fontSize: 13,
              color: _isDarkMode ? AppColors.grey300 : AppColors.grey700,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  void _showSavedFeedback() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Theme preference saved',
          style: TextStyle(fontFamily: 'Satoshi', color: AppColors.white),
        ),
        backgroundColor: AppColors.grey800,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}
