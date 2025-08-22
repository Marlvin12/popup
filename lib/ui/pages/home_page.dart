import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popup_app/app/configs/colors.dart';
import 'package:popup_app/app/configs/theme.dart';
import 'package:popup_app/ui/bloc/event_cubit.dart';
import 'package:popup_app/ui/widgets/card_event.dart';
import 'package:popup_app/ui/widgets/glass_container.dart';

import '../widgets/custom_app_bar.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'All';
  String _searchQuery = '';
  bool _isSearchVisible = false;

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
          child: Column(
            children: [
              const SizedBox(height: 12),
              _buildCustomAppBar(context),
              const SizedBox(height: 8),
              if (_isSearchVisible) _buildSearchBar(),
              _buildFilters(),
              const SizedBox(height: 8),
              BlocProvider(
                create: (context) => EventCubit()..getEvents(),
                child: BlocBuilder<EventCubit, EventState>(
                  builder: (context, state) {
                    if (state is EventError) {
                      return Center(child: Text(state.message));
                    } else if (state is EventLoaded) {
                      final filteredEvents = _filterEvents(state.events);
                      return Column(
                        children: filteredEvents
                            .map((event) => CardEvent(event: event))
                            .toList(),
                      );
                    } else {
                      return const Center(
                          child: CircularProgressIndicator());
                    }
                  },
                ),
              ),
              const SizedBox(height: 100), // Add space for bottom nav
            ],
          ),
        ),
      ),
    );
  }



  CustomAppBar _buildCustomAppBar(BuildContext context) {
    return CustomAppBar(
      child: Row(
        children: [
          const SizedBox(width: 8),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: AppColors.blackColor.withOpacity(0.2),
                  blurRadius: 35,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.accentColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.flash_on,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Image.asset("assets/images/ic_notification.png",
              width: 24, height: 24),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () {
              setState(() {
                _isSearchVisible = !_isSearchVisible;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: _isSearchVisible ? AppColors.primaryColor.withOpacity(0.1) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.search,
                color: _isSearchVisible ? AppColors.primaryColor : AppColors.textColor,
                size: 20,
              ),
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(35),
              color: AppColors.backgroundColor,
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.whiteColor,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.blackColor.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    image: const DecorationImage(
                      fit: BoxFit.cover,
                      image: AssetImage(
                        "assets/images/img_profile.jpeg",
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  "Campus",
                  style: AppTheme.blackTextStyle
                      .copyWith(fontWeight: AppTheme.bold, fontSize: 12),
                ),
                const SizedBox(width: 2),
                Image.asset(
                  "assets/images/ic_checklist.png",
                  width: 16,
                ),
                const SizedBox(width: 4),
              ],
            ),
          )
        ],
      ),
    );
  }



  Widget _buildFilters() {
    return Container(
      height: 50,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            _buildFilterPill("All"),
            const SizedBox(width: 8),
            _buildFilterPill("Food"),
            const SizedBox(width: 8),
            _buildFilterPill("Party"),
            const SizedBox(width: 8),
            _buildFilterPill("Study"),
            const SizedBox(width: 8),
            _buildFilterPill("Sports"),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _showFilterOptions,
              child: GlassContainer(
                padding: const EdgeInsets.all(8),
                borderRadius: BorderRadius.circular(12),
                blur: 5,
                opacity: 0.1,
                child: Icon(
                  Icons.tune,
                  color: AppColors.mutedColor,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPill(String text) {
    final bool isSelected = _selectedFilter == text;
    
    if (isSelected) {
      return GlassButton(
        onTap: () {
          setState(() {
            _selectedFilter = text;
          });
        },
        isPrimary: true,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        borderRadius: BorderRadius.circular(20),
        child: Text(
          text,
          style: AppTheme.whiteTextStyle.copyWith(
            fontWeight: AppTheme.medium,
            fontSize: 14,
          ),
        ),
      );
    }

    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      borderRadius: BorderRadius.circular(20),
      blur: 5,
      opacity: 0.05,
      color: Colors.white.withOpacity(0.7),
      border: Border.all(
        color: Colors.white.withOpacity(0.3),
        width: 0.5,
      ),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = text;
          });
        },
        child: Text(
          text,
          style: AppTheme.blackTextStyle.copyWith(
            color: AppColors.textColor,
            fontWeight: AppTheme.medium,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        borderRadius: BorderRadius.circular(16),
        blur: 10,
        opacity: 0.05,
        color: Colors.white.withOpacity(0.9),
        child: TextField(
          controller: _searchController,
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
          decoration: InputDecoration(
            hintText: 'Search events, places...',
            hintStyle: AppTheme.greyTextStyle.copyWith(fontSize: 14),
            border: InputBorder.none,
            icon: Icon(
              Icons.search,
              color: AppColors.mutedColor,
              size: 20,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        _searchController.clear();
                        _searchQuery = '';
                      });
                    },
                    child: Icon(
                      Icons.clear,
                      color: AppColors.mutedColor,
                      size: 20,
                    ),
                  )
                : null,
          ),
          style: AppTheme.blackTextStyle.copyWith(fontSize: 14),
        ),
      ),
    );
  }

  List<dynamic> _filterEvents(List<dynamic> events) {
    List<dynamic> filteredEvents = events;

    // Filter by category
    if (_selectedFilter != 'All') {
      filteredEvents = filteredEvents.where((event) {
        final tags = event.tags as List<String>;
        return tags.any((tag) => 
            tag.toLowerCase().contains(_selectedFilter.toLowerCase()));
      }).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filteredEvents = filteredEvents.where((event) {
        return event.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               event.location.toLowerCase().contains(_searchQuery.toLowerCase()) ||
               event.tags.any((tag) => tag.toLowerCase().contains(_searchQuery.toLowerCase()));
      }).toList();
    }

    return filteredEvents;
  }

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassContainer(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        blur: 20,
        opacity: 0.1,
        color: Colors.white.withOpacity(0.95),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Filter Options',
                    style: AppTheme.blackTextStyle.copyWith(
                      fontSize: 20,
                      fontWeight: AppTheme.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.close,
                      color: AppColors.mutedColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                'Categories',
                style: AppTheme.blackTextStyle.copyWith(
                  fontSize: 16,
                  fontWeight: AppTheme.semiBold,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['All', 'Food', 'Party', 'Study', 'Sports', 'Music', 'Tech', 'Arts']
                    .map((category) => GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedFilter = category;
                            });
                            Navigator.pop(context);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: _selectedFilter == category
                                  ? AppColors.primaryColor
                                  : AppColors.backgroundColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _selectedFilter == category
                                    ? AppColors.primaryColor
                                    : AppColors.dividerColor,
                              ),
                            ),
                            child: Text(
                              category,
                              style: AppTheme.blackTextStyle.copyWith(
                                color: _selectedFilter == category
                                    ? AppColors.whiteColor
                                    : AppColors.textColor,
                                fontWeight: AppTheme.medium,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 20),
              // Sort options
              Text(
                'Sort by',
                style: AppTheme.blackTextStyle.copyWith(
                  fontSize: 16,
                  fontWeight: AppTheme.semiBold,
                ),
              ),
              const SizedBox(height: 12),
              Column(
                children: [
                  _buildSortOption('Time (Soonest first)', true),
                  _buildSortOption('Distance (Nearest first)', false),
                  _buildSortOption('Popularity (Most RSVPs)', false),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortOption(String title, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: GlassContainer(
        padding: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(12),
        blur: 5,
        opacity: isSelected ? 0.1 : 0.05,
        color: isSelected 
            ? AppColors.primaryColor.withOpacity(0.1)
            : Colors.white.withOpacity(0.7),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: AppTheme.blackTextStyle.copyWith(
                fontSize: 14,
                fontWeight: AppTheme.medium,
                color: isSelected ? AppColors.primaryColor : AppColors.textColor,
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: AppColors.primaryColor,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
