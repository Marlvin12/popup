import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popup_app/app/configs/colors.dart';
import 'package:popup_app/app/configs/theme.dart';
import 'package:popup_app/ui/bloc/auth_cubit.dart';
import 'package:popup_app/ui/widgets/glass_container.dart';
import 'package:popup_app/data/user_model.dart';

class EnhancedProfilePage extends StatefulWidget {
  const EnhancedProfilePage({Key? key}) : super(key: key);

  @override
  State<EnhancedProfilePage> createState() => _EnhancedProfilePageState();
}

class _EnhancedProfilePageState extends State<EnhancedProfilePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          if (state is AuthAuthenticated) {
            return _buildProfileContent(state.user);
          } else {
            return _buildLoginPrompt();
          }
        },
      ),
    );
  }

  Widget _buildProfileContent(UserModel user) {
    return CustomScrollView(
      slivers: [
        _buildSliverAppBar(user),
        SliverToBoxAdapter(
          child: Column(
            children: [
              _buildProfileStats(user),
              _buildTabBar(),
              _buildTabBarView(user),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSliverAppBar(UserModel user) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: AppColors.primaryColor,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryColor,
                AppColors.primaryColor.withOpacity(0.8),
                const Color(0xFF1A1A2E),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 60),
                _buildProfileAvatar(user),
                const SizedBox(height: 16),
                Text(
                  user.fullName,
                  style: AppTheme.whiteTextStyle.copyWith(
                    fontSize: 24,
                    fontWeight: AppTheme.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '@${user.username ?? 'user'}',
                  style: AppTheme.whiteTextStyle.copyWith(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user.universityName ?? 'University Student',
                    style: AppTheme.whiteTextStyle.copyWith(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        IconButton(
          onPressed: _showSettingsMenu,
          icon: const Icon(Icons.more_vert, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildProfileAvatar(UserModel user) {
    return Stack(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 47,
            backgroundColor: Colors.white,
            backgroundImage: user.avatarUrl != null 
                ? NetworkImage(user.avatarUrl!) 
                : null,
            child: user.avatarUrl == null 
                ? Text(
                    user.fullName.isNotEmpty ? user.fullName[0].toUpperCase() : 'U',
                    style: AppTheme.blackTextStyle.copyWith(
                      fontSize: 36,
                      fontWeight: AppTheme.bold,
                      color: AppColors.primaryColor,
                    ),
                  )
                : null,
          ),
        ),
        if (user.campusVerified)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.verified,
                color: Colors.white,
                size: 16,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildProfileStats(UserModel user) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem('Buzz Score', user.buzzScore.toString(), Icons.flash_on),
          _buildStatItem('Streak', '${user.streakCount} days', Icons.local_fire_department),
          _buildStatItem('Events', user.totalEventsAttended.toString(), Icons.event),
          _buildStatItem('Created', user.eventsCreated.toString(), Icons.add_circle),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return GlassContainer(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primaryColor, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.blackTextStyle.copyWith(
              fontSize: 16,
              fontWeight: AppTheme.bold,
            ),
          ),
          Text(
            label,
            style: AppTheme.greyTextStyle.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primaryColor,
        unselectedLabelColor: Colors.grey,
        indicatorColor: AppColors.primaryColor,
        tabs: const [
          Tab(text: 'About'),
          Tab(text: 'Events'),
          Tab(text: 'Activity'),
        ],
      ),
    );
  }

  Widget _buildTabBarView(UserModel user) {
    return SizedBox(
      height: 400,
      child: TabBarView(
        controller: _tabController,
        children: [
          _buildAboutTab(user),
          _buildEventsTab(user),
          _buildActivityTab(user),
        ],
      ),
    );
  }

  Widget _buildAboutTab(UserModel user) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoItem('University', user.universityName ?? 'Not specified'),
          _buildInfoItem('Major', user.major ?? 'Not specified'),
          _buildInfoItem('Year', _getYearDisplayName(user.yearInSchool)),
          _buildInfoItem('Joined', _formatDate(user.createdAt)),
          _buildInfoItem('Last Active', _formatDate(user.lastActivity ?? user.updatedAt)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Edit profile functionality
                  },
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Profile'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    // Share profile functionality  
                  },
                  icon: const Icon(Icons.share),
                  label: const Text('Share'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEventsTab(UserModel user) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: GlassContainer(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Events Attended',
                        style: AppTheme.greyTextStyle.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.totalEventsAttended.toString(),
                        style: AppTheme.blackTextStyle.copyWith(
                          fontSize: 24,
                          fontWeight: AppTheme.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GlassContainer(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Events Created',
                        style: AppTheme.greyTextStyle.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.eventsCreated.toString(),
                        style: AppTheme.blackTextStyle.copyWith(
                          fontSize: 24,
                          fontWeight: AppTheme.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Recent Events',
            style: AppTheme.blackTextStyle.copyWith(
              fontSize: 18,
              fontWeight: AppTheme.semiBold,
            ),
          ),
          const SizedBox(height: 12),
          // TODO: Add list of recent events
          const Center(
            child: Text('Your recent events will appear here'),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityTab(UserModel user) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          GlassContainer(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.local_fire_department, color: Colors.orange),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${user.streakCount} day streak!',
                      style: AppTheme.blackTextStyle.copyWith(
                        fontWeight: AppTheme.semiBold,
                      ),
                    ),
                    Text(
                      'Keep it up!',
                      style: AppTheme.greyTextStyle.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // TODO: Add activity feed/timeline
          const Center(
            child: Text('Your activity timeline will appear here'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: AppTheme.greyTextStyle.copyWith(fontSize: 14),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.blackTextStyle.copyWith(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginPrompt() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.person_outline,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            'Please log in to view your profile',
            style: AppTheme.blackTextStyle.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/login');
            },
            child: const Text('Log In'),
          ),
        ],
      ),
    );
  }

  void _showSettingsMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Profile'),
              onTap: () {
                Navigator.pop(context);
                // Navigate to edit profile
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context);
                // Navigate to settings
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Sign Out', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                context.read<AuthCubit>().signOut();
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getYearDisplayName(YearInSchool? year) {
    if (year == null) return 'Not specified';
    switch (year) {
      case YearInSchool.freshman:
        return 'Freshman';
      case YearInSchool.sophomore:
        return 'Sophomore';
      case YearInSchool.junior:
        return 'Junior';
      case YearInSchool.senior:
        return 'Senior';
      case YearInSchool.graduate:
        return 'Graduate Student';
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 30) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '${months} month${months == 1 ? '' : 's'} ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '${years} year${years == 1 ? '' : 's'} ago';
    }
  }
}
