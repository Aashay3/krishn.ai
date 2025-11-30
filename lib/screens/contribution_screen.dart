import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../const/app_colors.dart';
import '../const/app_dimensions.dart';
import '../const/app_assets.dart';

class ContributionScreen extends StatelessWidget {
  const ContributionScreen({super.key});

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
          'Support Krishna AI',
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
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        AppDimensions.verticalSpaceLarge,

                        // Header Icon
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.white.withValues(alpha: 0.1),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.sacredOrange.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 30,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.favorite_rounded,
                            size: 40,
                            color: AppColors.sacredOrange,
                          ),
                        ),

                        AppDimensions.verticalSpaceLarge,

                        // Title
                        const Text(
                          'Help Keep Krishna AI Free',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        AppDimensions.verticalSpaceMedium,

                        // Description
                        const Text(
                          'Krishna AI is a free spiritual guidance platform. Your generous support helps us maintain and improve this service for everyone seeking wisdom and peace.',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 16,
                            color: AppColors.grey300,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        AppDimensions.verticalSpaceXLarge,

                        // Crypto Section
                        _buildSectionTitle('Cryptocurrency'),
                        AppDimensions.verticalSpaceMedium,

                        _buildCryptoCard(
                          context,
                          title: 'Bitcoin (BTC)',
                          address: 'bc1q...example...address',
                          qrImage: AppAssets.btcQr,
                        ),

                        AppDimensions.verticalSpaceMedium,

                        _buildCryptoCard(
                          context,
                          title: 'Ethereum (ETH)',
                          address: '0x...example...address',
                          qrImage: AppAssets.ethQr,
                        ),

                        AppDimensions.verticalSpaceXLarge,

                        // Other Ways Section
                        _buildSectionTitle('Other Ways to Support'),
                        AppDimensions.verticalSpaceMedium,

                        _buildSupportCard(
                          icon: Icons.share_rounded,
                          title: 'Share Krishna AI',
                          description: 'Tell your friends and family about us',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              _buildSnackBar('Share coming soon!'),
                            );
                          },
                        ),

                        AppDimensions.verticalSpaceMedium,

                        _buildSupportCard(
                          icon: Icons.star_rounded,
                          title: 'Rate Us',
                          description: 'Leave a review on the app store',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              _buildSnackBar('Rating coming soon!'),
                            );
                          },
                        ),

                        AppDimensions.verticalSpaceMedium,

                        _buildSupportCard(
                          icon: Icons.feedback_rounded,
                          title: 'Send Feedback',
                          description: 'Help us improve with your suggestions',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              _buildSnackBar('Feedback coming soon!'),
                            );
                          },
                        ),

                        AppDimensions.verticalSpaceXLarge,

                        // Thank you message
                        Container(
                          padding: AppDimensions.paddingLarge,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.softGold.withValues(alpha: 0.1),
                                AppColors.sacredOrange.withValues(alpha: 0.1),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: AppDimensions.borderRadiusLarge,
                            border: Border.all(
                              color: AppColors.softGold.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.emoji_emotions_rounded,
                                size: 32,
                                color: AppColors.softGold,
                              ),
                              AppDimensions.verticalSpaceSmall,
                              const Text(
                                'Thank You!',
                                style: TextStyle(
                                  fontFamily: 'Satoshi',
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.white,
                                ),
                              ),
                              AppDimensions.verticalSpaceSmall,
                              const Text(
                                'Your support means the world to us. May Krishna bless you abundantly.',
                                style: TextStyle(
                                  fontFamily: 'Satoshi',
                                  fontSize: 14,
                                  color: AppColors.grey300,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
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

  Widget _buildCryptoCard(
    BuildContext context, {
    required String title,
    required String address,
    required String qrImage,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.05),
        borderRadius: AppDimensions.borderRadiusMedium,
        border: Border.all(color: AppColors.white.withValues(alpha: 0.1)),
      ),
      child: Padding(
        padding: AppDimensions.paddingLarge,
        child: Column(
          children: [
            // Title
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Satoshi',
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.white,
              ),
            ),

            AppDimensions.verticalSpaceMedium,

            // QR Code
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: AppDimensions.borderRadiusMedium,
              ),
              padding: const EdgeInsets.all(8),
              child: Image.asset(qrImage, fit: BoxFit.contain),
            ),

            AppDimensions.verticalSpaceMedium,

            // Address
            Container(
              padding: AppDimensions.paddingMedium,
              decoration: BoxDecoration(
                color: AppColors.black.withValues(alpha: 0.3),
                borderRadius: AppDimensions.borderRadiusMedium,
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.05),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      address,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: AppColors.grey300,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  AppDimensions.horizontalSpaceSmall,
                  IconButton(
                    icon: const Icon(
                      Icons.copy_rounded,
                      size: 18,
                      color: AppColors.sacredOrange,
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: address));
                      ScaffoldMessenger.of(context).showSnackBar(
                        _buildSnackBar('Address copied to clipboard'),
                      );
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportCard({
    required IconData icon,
    required String title,
    required String description,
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
                    description,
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

  SnackBar _buildSnackBar(String message) {
    return SnackBar(
      content: Text(
        message,
        style: const TextStyle(fontFamily: 'Satoshi', color: AppColors.white),
      ),
      backgroundColor: AppColors.grey800,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
