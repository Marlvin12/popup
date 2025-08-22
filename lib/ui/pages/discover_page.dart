import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popup_app/app/configs/colors.dart';
import 'package:popup_app/app/configs/theme.dart';
import 'package:popup_app/ui/bloc/event_cubit.dart';
import 'package:popup_app/ui/widgets/glass_container.dart';
import 'package:popup_app/ui/widgets/card_event.dart';
import 'package:popup_app/data/event_model.dart';

class DiscoverPage extends StatefulWidget {
  const DiscoverPage({Key? key}) : super(key: key);

  @override
  State<DiscoverPage> createState() => _DiscoverPageState();
}

class _DiscoverPageState extends State<DiscoverPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  bool _isSearching = false;

  final List<String> _categories = [
    'All', 'Party', 'Food', 'Sports', 'Study', 'Music', 'Social', 'Academic'
  ];

  final List<Map<String, dynamic>> _trendingTopics = [
    {'title': 'Campus Events', 'count': '247 events', 'icon': Icons.event},
    {'title': 'Study Groups', 'count': '89 groups', 'icon': Icons.school},
    {'title': 'Sports', 'count': '156 activities', 'icon': Icons.sports},
    {'title': 'Food & Dining', 'count': '78 spots', 'icon': Icons.restaurant},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _isSearching
              ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Search events, people, groups...',
                    border: InputBorder.none,
                    hintStyle: AppTheme.greyTextStyle,
                  ),
                  style: AppTheme.blackTextStyle,
                  onChanged: (value) {
                    _performSearch(value);
                  },
                )
              : Text(
                  'Discover',
                  style: AppTheme.blackTextStyle.copyWith(
                    fontSize: 20,
                    fontWeight: AppTheme.bold,
                  ),
                ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                }
              });
            },
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: AppColors.blackColor,
            ),
          ),
          IconButton(
            onPressed: _showFilterOptions,
            icon: const Icon(
              Icons.tune,
              color: AppColors.blackColor,
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primaryColor,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Trending'),
            Tab(text: 'Events'),
            Tab(text: 'People'),
            Tab(text: 'Groups'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTrendingTab(),
          _buildEventsTab(),
          _buildPeopleTab(),
          _buildGroupsTab(),
        ],
      ),
    );
  }

  Widget _buildTrendingTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Trending Now', 'What\'s hot on campus'),
          const SizedBox(height: 16),
          _buildTrendingTopics(),
          const SizedBox(height: 24),
          _buildSectionHeader('Hot Events', 'Don\'t miss out'),
          const SizedBox(height: 16),
          _buildHotEvents(),
          const SizedBox(height: 24),
          _buildSectionHeader('Popular This Week', 'Most engaged'),
          const SizedBox(height: 16),
          _buildPopularContent(),
        ],
      ),
    );
  }

  Widget _buildEventsTab() {
    return Column(
      children: [
        _buildCategoryFilter(),
        Expanded(
          child: BlocProvider(
            create: (context) => EventCubit()..getEvents(),
            child: BlocBuilder<EventCubit, EventState>(
              builder: (context, state) {
                if (state is EventLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is EventError) {
                  return Center(child: Text(state.message));
                } else if (state is EventLoaded) {
                  final filteredEvents = _filterEventsByCategory(state.events);
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredEvents.length,
                    itemBuilder: (context, index) {
                      return CardEvent(event: filteredEvents[index]);
                    },
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPeopleTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('Suggested for You', 'Based on your interests'),
        const SizedBox(height: 16),
        _buildPeopleGrid([
          {'name': 'Alex Johnson', 'major': 'Computer Science', 'mutual': '12 mutual friends', 'avatar': 'https://i.pravatar.cc/150?img=1'},
          {'name': 'Sarah Williams', 'major': 'Business', 'mutual': '8 mutual friends', 'avatar': 'https://i.pravatar.cc/150?img=2'},
          {'name': 'Mike Chen', 'major': 'Engineering', 'mutual': '15 mutual friends', 'avatar': 'https://i.pravatar.cc/150?img=3'},
          {'name': 'Emma Davis', 'major': 'Psychology', 'mutual': '5 mutual friends', 'avatar': 'https://i.pravatar.cc/150?img=4'},
        ]),
        const SizedBox(height: 24),
        _buildSectionHeader('Active Members', 'Most engaged users'),
        const SizedBox(height: 16),
        _buildActiveUsers(),
      ],
    );
  }

  Widget _buildGroupsTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSectionHeader('Recommended Groups', 'Join communities'),
        const SizedBox(height: 16),
        _buildGroupsList([
          {'name': 'CS Study Group', 'members': 45, 'description': 'Weekly study sessions and coding help', 'category': 'Study'},
          {'name': 'Basketball Club', 'members': 28, 'description': 'Pickup games every week', 'category': 'Sports'},
          {'name': 'Photography Society', 'members': 67, 'description': 'Share and learn photography skills', 'category': 'Arts'},
          {'name': 'Entrepreneurship Club', 'members': 89, 'description': 'Network and build startups together', 'category': 'Business'},
        ]),
        const SizedBox(height: 24),
        _buildSectionHeader('Trending Groups', 'Popular this week'),
        const SizedBox(height: 16),
        _buildTrendingGroups(),
      ],
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.blackTextStyle.copyWith(
            fontSize: 18,
            fontWeight: AppTheme.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: AppTheme.greyTextStyle.copyWith(fontSize: 14),
        ),
      ],
    );
  }

  Widget _buildTrendingTopics() {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _trendingTopics.length,
        itemBuilder: (context, index) {
          final topic = _trendingTopics[index];
          return Container(
            width: 160,
            margin: const EdgeInsets.only(right: 12),
            child: GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    topic['icon'],
                    color: AppColors.primaryColor,
                    size: 32,
                  ),
                  const Spacer(),
                  Text(
                    topic['title'],
                    style: AppTheme.blackTextStyle.copyWith(
                      fontWeight: AppTheme.semiBold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    topic['count'],
                    style: AppTheme.greyTextStyle.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHotEvents() {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 5,
        itemBuilder: (context, index) {
          return Container(
            width: 300,
            margin: const EdgeInsets.only(right: 12),
            child: GlassContainer(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.trending_up, color: Colors.red, size: 16),
                            const SizedBox(width: 4),
                            Text('HOT', style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Text('2h left', style: AppTheme.greyTextStyle.copyWith(fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Epic Glow Paint Party',
                    style: AppTheme.blackTextStyle.copyWith(
                      fontSize: 16,
                      fontWeight: AppTheme.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Student Union - Main Hall',
                    style: AppTheme.greyTextStyle.copyWith(fontSize: 12),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Icon(Icons.people, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('247 going', style: AppTheme.greyTextStyle.copyWith(fontSize: 12)),
                      const Spacer(),
                      Row(
                        children: [
                          Icon(Icons.local_fire_department, size: 16, color: Colors.orange),
                          Text('95', style: AppTheme.greyTextStyle.copyWith(fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPopularContent() {
    return Column(
      children: List.generate(3, (index) {
        return GlassContainer(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  [Icons.event, Icons.group, Icons.school][index],
                  color: AppColors.primaryColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ['Coffee & Code Meetup', 'Photography Club', 'Study Group'][index],
                      style: AppTheme.blackTextStyle.copyWith(
                        fontWeight: AppTheme.semiBold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      ['145 interactions', '89 new members', '67 active members'][index],
                      style: AppTheme.greyTextStyle.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '#${index + 1}',
                  style: TextStyle(
                    color: AppColors.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = category;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryColor : Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  category,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey[700],
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeopleGrid(List<Map<String, String>> people) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: people.length,
      itemBuilder: (context, index) {
        final person = people[index];
        return GlassContainer(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundImage: NetworkImage(person['avatar']!),
              ),
              const SizedBox(height: 12),
              Text(
                person['name']!,
                style: AppTheme.blackTextStyle.copyWith(
                  fontWeight: AppTheme.semiBold,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                person['major']!,
                style: AppTheme.greyTextStyle.copyWith(fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                person['mutual']!,
                style: AppTheme.greyTextStyle.copyWith(fontSize: 10),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: const Text('Connect', style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActiveUsers() {
    return Column(
      children: List.generate(4, (index) {
        return GlassContainer(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Stack(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=${index + 5}'),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
            title: Text('User ${index + 1}', style: AppTheme.blackTextStyle.copyWith(fontWeight: AppTheme.semiBold)),
            subtitle: Text('Active 2 minutes ago', style: AppTheme.greyTextStyle.copyWith(fontSize: 12)),
            trailing: OutlinedButton(
              onPressed: () {},
              child: const Text('Follow'),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildGroupsList(List<Map<String, dynamic>> groups) {
    return Column(
      children: groups.map((group) {
        return GlassContainer(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.group, color: AppColors.primaryColor),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          group['name'],
                          style: AppTheme.blackTextStyle.copyWith(
                            fontWeight: AppTheme.semiBold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '${group['members']} members • ${group['category']}',
                          style: AppTheme.greyTextStyle.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                group['description'],
                style: AppTheme.greyTextStyle.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {},
                      child: const Text('View'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                      ),
                      child: const Text('Join'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTrendingGroups() {
    return Column(
      children: List.generate(3, (index) {
        return GlassContainer(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primaryColor.withOpacity(0.1),
              child: const Icon(Icons.group, color: AppColors.primaryColor),
            ),
            title: Text('Trending Group ${index + 1}', style: AppTheme.blackTextStyle.copyWith(fontWeight: AppTheme.semiBold)),
            subtitle: Text('${[156, 89, 67][index]} new members this week', style: AppTheme.greyTextStyle.copyWith(fontSize: 12)),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.trending_up, color: Colors.orange, size: 16),
                  Text(' +${[45, 23, 18][index]}%', style: TextStyle(color: Colors.orange, fontSize: 10)),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  List<EventModel> _filterEventsByCategory(List<EventModel> events) {
    if (_selectedCategory == 'All') {
      return events;
    }
    return events.where((event) => 
        event.category.name.toLowerCase() == _selectedCategory.toLowerCase()).toList();
  }

  void _performSearch(String query) {
    // TODO: Implement search functionality
    print('Searching for: $query');
  }

  void _showFilterOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter Options',
              style: AppTheme.blackTextStyle.copyWith(
                fontSize: 18,
                fontWeight: AppTheme.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.location_on),
              title: const Text('Nearby Only'),
              trailing: Switch(
                value: false,
                onChanged: (value) {},
              ),
            ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('This Week'),
              trailing: Switch(
                value: true,
                onChanged: (value) {},
              ),
            ),
            ListTile(
              leading: const Icon(Icons.verified),
              title: const Text('Verified Only'),
              trailing: Switch(
                value: false,
                onChanged: (value) {},
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Apply Filters'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
