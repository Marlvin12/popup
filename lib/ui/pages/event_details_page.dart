import 'package:flutter/material.dart';
import 'package:popup_app/app/configs/colors.dart';
import 'package:popup_app/app/configs/theme.dart';
import 'package:popup_app/data/event_model.dart';
import 'package:popup_app/ui/widgets/glass_container.dart';
import 'dart:ui';

class EventDetailsPage extends StatelessWidget {
  final EventModel event;

  const EventDetailsPage({required this.event, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildHeroSection(context),
              SliverToBoxAdapter(
                child: _buildContent(context),
              ),
            ],
          ),
          _buildFooterActions(context),
        ],
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: AppColors.surfaceColor,
      leading: GlassContainer(
        margin: const EdgeInsets.all(8),
        width: 40,
        height: 40,
        borderRadius: BorderRadius.circular(12),
        blur: 10,
        opacity: 0.1,
        color: Colors.black.withOpacity(0.3),
        child: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      actions: [
        GlassContainer(
          margin: const EdgeInsets.all(8),
          width: 40,
          height: 40,
          borderRadius: BorderRadius.circular(12),
          blur: 10,
          opacity: 0.1,
          color: Colors.black.withOpacity(0.3),
          child: IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.white),
            onPressed: () {},
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Event Image
            Container(
              decoration: BoxDecoration(
                gradient: _parseGradient(event.gradient),
              ),
            ),
            // Dark overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.5),
                  ],
                ),
              ),
            ),
            // Top Labels
            Positioned(
              top: 100,
              right: 16,
              child: Column(
                children: [
                  if (event.countdownMinutes > 0)
                    GlassContainer(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      borderRadius: BorderRadius.circular(12),
                      blur: 10,
                      opacity: 0.1,
                      color: Colors.white.withOpacity(0.3),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.access_time,
                            color: Colors.white,
                            size: 12,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            event.countdownFormatted,
                            style: AppTheme.whiteTextStyle.copyWith(
                              fontSize: 12,
                              fontWeight: AppTheme.medium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  GlassContainer(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    borderRadius: BorderRadius.circular(12),
                    blur: 10,
                    opacity: 0.1,
                    color: Colors.white.withOpacity(0.3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Colors.white,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '0.2mi',
                          style: AppTheme.whiteTextStyle.copyWith(
                            fontSize: 12,
                            fontWeight: AppTheme.medium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Container(
      color: AppColors.backgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: AppTheme.blackTextStyle.copyWith(
                    fontSize: 24,
                    fontWeight: AppTheme.bold,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  event.location,
                  style: AppTheme.greyTextStyle.copyWith(
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  event.description ?? 'No description available',
                  style: AppTheme.blackTextStyle.copyWith(
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                _buildMetaRow(),
                const SizedBox(height: 24),
                _buildMapCard(),
              ],
            ),
          ),
          const SizedBox(height: 100), // Space for footer actions
        ],
      ),
    );
  }

  Widget _buildMetaRow() {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(20),
      blur: 15,
      opacity: 0.05,
      color: Colors.white.withOpacity(0.95),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildMetaItem(
            icon: Icons.check_circle,
            value: event.rsvpCount.toString(),
            label: 'Going',
            color: AppColors.primaryColor,
          ),
          _buildMetaItem(
            icon: Icons.access_time,
            value: _formatEndTime(event.endTime),
            label: 'Ends',
            color: AppColors.primaryColor,
          ),
          _buildMetaItem(
            icon: Icons.local_fire_department,
            value: event.rsvpCount > 100 ? '🔥 Hot' : '✨ New',
            label: 'Heat',
            color: AppColors.warningColor,
          ),
        ],
      ),
    );
  }

  Widget _buildMetaItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 20,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.blackTextStyle.copyWith(
            fontSize: 16,
            fontWeight: AppTheme.semiBold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTheme.greyTextStyle.copyWith(
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildMapCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              height: 150,
              decoration: BoxDecoration(
                color: AppColors.backgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 24,
                      color: AppColors.mutedColor,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      event.location,
                      style: AppTheme.blackTextStyle.copyWith(
                        fontSize: 14,
                        color: AppColors.mutedColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterActions(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: GlassContainer(
        padding: const EdgeInsets.all(16),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        blur: 20,
        opacity: 0.1,
        color: Colors.white.withOpacity(0.95),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 0.5,
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: GlassButton(
                  height: 56,
                  isPrimary: true,
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('RSVP confirmed! 🎉')),
                    );
                  },
                  child: Center(
                    child: Text(
                      "I'm Going",
                      style: AppTheme.whiteTextStyle.copyWith(
                        fontSize: 16,
                        fontWeight: AppTheme.semiBold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GlassButton(
                  height: 56,
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.white.withOpacity(0.1),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Joining chat... 💬')),
                    );
                  },
                  child: Center(
                    child: Text(
                      'Join Chat',
                      style: AppTheme.blackTextStyle.copyWith(
                        fontSize: 16,
                        fontWeight: AppTheme.semiBold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  LinearGradient _parseGradient(String gradientString) {
    // Default gradient as fallback
    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF4C6FFF),
        Color(0xFF8B5CF6),
      ],
    );
  }

  String _formatEndTime(DateTime endTime) {
    final hour = endTime.hour;
    final minute = endTime.minute;
    final amPm = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final displayMinute = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMinute$amPm';
  }
}
