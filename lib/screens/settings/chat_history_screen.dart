import 'package:flutter/material.dart';
import '../../const/app_colors.dart';
import '../../const/app_dimensions.dart';

class ChatHistoryScreen extends StatelessWidget {
  const ChatHistoryScreen({super.key});

  // Mock data for chat history
  final List<Map<String, dynamic>> _chatHistory = const [
    {
      'date': '2025-11-19',
      'time': '14:30',
      'preview': 'What is the meaning of life according to Bhagavad Gita?',
      'messageCount': 8,
    },
    {
      'date': '2025-11-18',
      'time': '10:15',
      'preview': 'How can I find inner peace in difficult times?',
      'messageCount': 12,
    },
    {
      'date': '2025-11-17',
      'time': '16:45',
      'preview': 'Explain the concept of Karma to me',
      'messageCount': 6,
    },
    {
      'date': '2025-11-16',
      'time': '09:20',
      'preview': 'What does Krishna teach about handling stress?',
      'messageCount': 10,
    },
  ];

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
          'Chat History',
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
                          'Your Conversations',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'View your past conversations with Krishna AI',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 14,
                            color: AppColors.grey400,
                          ),
                        ),

                        AppDimensions.verticalSpaceLarge,

                        // Chat History List
                        ..._chatHistory.map(
                          (chat) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildChatHistoryItem(
                              context,
                              date: chat['date'] as String,
                              time: chat['time'] as String,
                              preview: chat['preview'] as String,
                              messageCount: chat['messageCount'] as int,
                            ),
                          ),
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

  Widget _buildChatHistoryItem(
    BuildContext context, {
    required String date,
    required String time,
    required String preview,
    required int messageCount,
  }) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Opening chat...',
              style: TextStyle(fontFamily: 'Satoshi', color: AppColors.white),
            ),
            backgroundColor: AppColors.grey800,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      borderRadius: AppDimensions.borderRadiusMedium,
      child: Container(
        padding: AppDimensions.paddingMedium,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.05),
          borderRadius: AppDimensions.borderRadiusMedium,
          border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.krishnaGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _formatDate(date),
                    style: const TextStyle(
                      fontFamily: 'Satoshi',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.krishnaGreen,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  time,
                  style: const TextStyle(
                    fontFamily: 'Satoshi',
                    fontSize: 11,
                    color: AppColors.grey500,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 12,
                        color: AppColors.grey400,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$messageCount',
                        style: const TextStyle(
                          fontFamily: 'Satoshi',
                          fontSize: 11,
                          color: AppColors.grey400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              preview,
              style: const TextStyle(
                fontFamily: 'Satoshi',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.white,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text(
                  'Tap to view conversation',
                  style: TextStyle(
                    fontFamily: 'Satoshi',
                    fontSize: 12,
                    color: AppColors.grey500,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 12,
                  color: AppColors.grey600,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String date) {
    final parts = date.split('-');
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[int.parse(parts[1]) - 1];
    return '$month ${parts[2]}';
  }
}
