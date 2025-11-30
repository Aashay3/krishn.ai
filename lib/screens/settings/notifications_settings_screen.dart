import 'package:flutter/material.dart';
import '../../const/app_colors.dart';
import '../../const/app_dimensions.dart';

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  State<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends State<NotificationsSettingsScreen> {
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _dailyWisdom = true;
  bool _chatReminders = true;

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
          'Notifications',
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
                          'Manage Notifications',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Control how Krishna AI keeps you informed',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 14,
                            color: AppColors.grey400,
                          ),
                        ),

                        AppDimensions.verticalSpaceLarge,

                        _buildNotificationToggle(
                          title: 'Push Notifications',
                          subtitle: 'Receive notifications on your device',
                          icon: Icons.notifications_rounded,
                          value: _pushNotifications,
                          onChanged: (value) {
                            setState(() {
                              _pushNotifications = value;
                            });
                            _showSavedFeedback();
                          },
                        ),

                        AppDimensions.verticalSpaceMedium,

                        _buildNotificationToggle(
                          title: 'Email Notifications',
                          subtitle: 'Get updates via email',
                          icon: Icons.email_rounded,
                          value: _emailNotifications,
                          onChanged: (value) {
                            setState(() {
                              _emailNotifications = value;
                            });
                            _showSavedFeedback();
                          },
                        ),

                        AppDimensions.verticalSpaceMedium,

                        _buildNotificationToggle(
                          title: 'Daily Wisdom',
                          subtitle: 'Receive daily spiritual quotes',
                          icon: Icons.auto_awesome_rounded,
                          value: _dailyWisdom,
                          onChanged: (value) {
                            setState(() {
                              _dailyWisdom = value;
                            });
                            _showSavedFeedback();
                          },
                        ),

                        AppDimensions.verticalSpaceMedium,

                        _buildNotificationToggle(
                          title: 'Chat Reminders',
                          subtitle: 'Reminders for ongoing conversations',
                          icon: Icons.chat_bubble_rounded,
                          value: _chatReminders,
                          onChanged: (value) {
                            setState(() {
                              _chatReminders = value;
                            });
                            _showSavedFeedback();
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

  Widget _buildNotificationToggle({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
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
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.krishnaGreen,
            activeTrackColor: AppColors.krishnaGreen.withValues(alpha: 0.5),
            inactiveThumbColor: AppColors.grey500,
            inactiveTrackColor: AppColors.grey700,
          ),
        ],
      ),
    );
  }

  void _showSavedFeedback() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Notification settings saved',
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
