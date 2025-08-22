import 'package:flutter/material.dart';
import 'package:popup_app/app/configs/colors.dart';
import 'package:popup_app/app/configs/theme.dart';
import 'package:popup_app/app/resources/constant/named_routes.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Spacer(flex: 2),
              _buildHeroIcon(),
              const SizedBox(height: 32),
              _buildTitle(),
              const SizedBox(height: 16),
              _buildSubtitle(),
              const SizedBox(height: 48),
              _buildContinueButton(context),
              const Spacer(flex: 3),
              _buildFooterText(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroIcon() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryColor, AppColors.accentColor],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: const Icon(
        Icons.flash_on,
        color: Colors.white,
        size: 48,
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      'See it before it\'s gone',
      style: AppTheme.blackTextStyle.copyWith(
        fontSize: 28,
        fontWeight: AppTheme.bold,
        height: 1.2,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildSubtitle() {
    return Text(
      'Real-time pop-ups from your campus',
      style: AppTheme.greyTextStyle.copyWith(
        fontSize: 16,
        height: 1.5,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildContinueButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.pushReplacementNamed(context, NamedRoutes.homeScreen);
          },
          child: Center(
            child: Text(
              'Continue with .edu email',
              style: AppTheme.whiteTextStyle.copyWith(
                fontSize: 16,
                fontWeight: AppTheme.semiBold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooterText() {
    return Text(
      'Built for your campus. Privacy first.',
      style: AppTheme.greyTextStyle.copyWith(
        fontSize: 12,
      ),
      textAlign: TextAlign.center,
    );
  }
}
