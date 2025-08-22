import 'package:flutter/material.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:popup_app/app/configs/colors.dart';
import 'package:popup_app/app/configs/theme.dart';
import 'package:popup_app/data/event_model.dart';
import 'package:popup_app/ui/widgets/glass_container.dart';
import 'dart:ui';

class CardEvent extends StatelessWidget {
  final EventModel event;

  const CardEvent({required this.event, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          '/event-details',
          arguments: event,
        );
      },
      child: GlassContainer(
        margin: const EdgeInsets.only(bottom: 16),
        borderRadius: BorderRadius.circular(20),
        blur: 10,
        opacity: 0.05,
        color: Colors.white.withOpacity(0.95),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.8),
            blurRadius: 0,
            offset: const Offset(0, 1),
            // inset: true, // Removed deprecated parameter
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 0.5,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildEventImage(context),
            _buildEventInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildEventImage(BuildContext context) {
    return Container(
      height: 280,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Stack(
        children: [
          // Event Image with Gradient
          Container(
            width: double.infinity,
            height: 280,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              gradient: _parseGradient(event.gradient),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              child: Stack(
                children: [
                  // Background Image (if available)
                  if (event.imageUrl.isNotEmpty)
                    BlurHash(
                      hash: event.imageHash ?? 'L5H2EC=PM+yV_3t7t7R**0o#DgR4',
                      image: event.imageUrl,
                      imageFit: BoxFit.cover,
                    ),
                  // Dark overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Top Labels
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (event.isLive)
                  GlassContainer(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    borderRadius: BorderRadius.circular(8),
                    blur: 5,
                    opacity: 0.2,
                    color: AppColors.primaryColor.withOpacity(0.9),
                    child: Text(
                      'LIVE',
                      style: AppTheme.whiteTextStyle.copyWith(
                        fontSize: 11,
                        fontWeight: AppTheme.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                const Spacer(),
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
              ],
            ),
          ),
          // Action Buttons
          Positioned(
            top: 60,
            right: 16,
            child: Column(
              children: [
                _buildActionButton(
                  icon: Icons.check_circle,
                  count: event.rsvpCount,
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _buildActionButton(
                  icon: Icons.bookmark_border,
                  onTap: () {},
                ),
                const SizedBox(height: 8),
                _buildActionButton(
                  icon: Icons.share,
                  onTap: () {},
                ),
              ],
            ),
          ),
          // Bottom Info
          Positioned(
            bottom: 16,
            left: 16,
            right: 80,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: AppTheme.whiteTextStyle.copyWith(
                    fontSize: 18,
                    fontWeight: AppTheme.bold,
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  event.location,
                  style: AppTheme.whiteTextStyle.copyWith(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                _buildTags(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    int? count,
    required VoidCallback onTap,
  }) {
    return GlassContainer(
      width: 40,
      height: count != null ? 48 : 40,
      borderRadius: BorderRadius.circular(12),
      blur: 10,
      opacity: 0.1,
      color: Colors.white.withOpacity(0.3),
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 16,
            ),
            if (count != null) ...[
              const SizedBox(height: 2),
              Text(
                count > 999 ? '999+' : count.toString(),
                style: AppTheme.whiteTextStyle.copyWith(
                  fontSize: 10,
                  fontWeight: AppTheme.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTags() {
    return Wrap(
      spacing: 6,
      children: event.tags.take(3).map((tag) => GlassContainer(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        borderRadius: BorderRadius.circular(8),
        blur: 5,
        opacity: 0.1,
        color: Colors.white.withOpacity(0.25),
        child: Text(
          tag,
          style: AppTheme.whiteTextStyle.copyWith(
            fontSize: 11,
            fontWeight: AppTheme.medium,
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildEventInfo() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Creator Avatar
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primaryColor,
            child: Text(
              event.creatorName?.isNotEmpty == true ? event.creatorName![0].toUpperCase() : 'E',
              style: AppTheme.whiteTextStyle.copyWith(
                fontSize: 14,
                fontWeight: AppTheme.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Event Meta Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'by ${event.creatorName}',
                  style: AppTheme.blackTextStyle.copyWith(
                    fontSize: 12,
                    color: AppColors.mutedColor,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.people,
                      size: 14,
                      color: AppColors.mutedColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${event.rsvpCount} going',
                      style: AppTheme.blackTextStyle.copyWith(
                        fontSize: 12,
                        color: AppColors.mutedColor,
                      ),
                    ),
                    if (event.maxSpots > 0) ...[
                      Text(
                        ' • ${event.maxSpots - event.rsvpCount} spots left',
                        style: AppTheme.blackTextStyle.copyWith(
                          fontSize: 12,
                          color: AppColors.mutedColor,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          // Category Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              event.category.name.toUpperCase(),
              style: AppTheme.blackTextStyle.copyWith(
                fontSize: 11,
                fontWeight: AppTheme.medium,
                color: AppColors.primaryColor,
              ),
            ),
          ),
        ],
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
}
