import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:popup_app/app/configs/colors.dart';
import 'package:popup_app/app/configs/theme.dart';
import 'package:popup_app/ui/bloc/auth_cubit.dart';
import 'package:popup_app/ui/widgets/glass_container.dart';

class InboxPage extends StatefulWidget {
  const InboxPage({Key? key}) : super(key: key);

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends State<InboxPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchVisible = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          return _buildInboxContent();
        } else {
          return _buildLoginPrompt();
        }
      },
    );
  }

  Widget _buildInboxContent() {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
        title: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _isSearchVisible
              ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Search messages...',
                    border: InputBorder.none,
                    hintStyle: AppTheme.greyTextStyle,
                  ),
                  style: AppTheme.blackTextStyle,
                  onChanged: (value) {
                    // TODO: Implement search functionality
                  },
                )
              : Text(
                  'Messages',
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
                _isSearchVisible = !_isSearchVisible;
                if (!_isSearchVisible) {
                  _searchController.clear();
                }
              });
            },
            icon: Icon(
              _isSearchVisible ? Icons.close : Icons.search,
              color: AppColors.blackColor,
            ),
          ),
          IconButton(
            onPressed: _showOptionsMenu,
            icon: const Icon(
              Icons.more_vert,
              color: AppColors.blackColor,
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primaryColor,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Groups'),
            Tab(text: 'Events'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAllMessagesTab(),
          _buildGroupMessagesTab(),
          _buildEventMessagesTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _startNewConversation,
        backgroundColor: AppColors.primaryColor,
        child: const Icon(Icons.message, color: Colors.white),
      ),
    );
  }

  Widget _buildAllMessagesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildMessageTile(
          name: 'Jenny Wilson',
          message: 'Hey! Are you coming to the glow paint party tonight?',
          time: '2m ago',
          unreadCount: 3,
          avatar: 'https://i.pravatar.cc/150?img=2',
          isOnline: true,
        ),
        _buildMessageTile(
          name: 'Mike Johnson',
          message: 'Thanks for organizing the basketball game!',
          time: '15m ago',
          unreadCount: 0,
          avatar: 'https://i.pravatar.cc/150?img=3',
          isOnline: false,
        ),
        _buildMessageTile(
          name: 'Study Group Chat',
          message: 'Sarah: Anyone have notes from yesterday?',
          time: '1h ago',
          unreadCount: 7,
          avatar: null,
          isGroup: true,
          isOnline: false,
        ),
        _buildMessageTile(
          name: 'Alex Chen',
          message: 'The coffee meetup was awesome! 😊',
          time: '2h ago',
          unreadCount: 0,
          avatar: 'https://i.pravatar.cc/150?img=4',
          isOnline: true,
        ),
        _buildMessageTile(
          name: 'Event Notifications',
          message: 'Reminder: Open Mic Night starts in 30 minutes',
          time: '3h ago',
          unreadCount: 1,
          avatar: null,
          isSystem: true,
          isOnline: false,
        ),
      ],
    );
  }

  Widget _buildGroupMessagesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildMessageTile(
          name: 'Study Group Chat',
          message: 'Sarah: Anyone have notes from yesterday?',
          time: '1h ago',
          unreadCount: 7,
          avatar: null,
          isGroup: true,
          memberCount: 12,
          isOnline: false,
        ),
        _buildMessageTile(
          name: 'Basketball Team',
          message: 'Mike: Game rescheduled to 6 PM',
          time: '4h ago',
          unreadCount: 2,
          avatar: null,
          isGroup: true,
          memberCount: 8,
          isOnline: false,
        ),
        _buildMessageTile(
          name: 'CS Club',
          message: 'Alex: Next meetup agenda is ready',
          time: '1d ago',
          unreadCount: 0,
          avatar: null,
          isGroup: true,
          memberCount: 25,
          isOnline: false,
        ),
      ],
    );
  }

  Widget _buildEventMessagesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildMessageTile(
          name: 'Glow Paint Party',
          message: 'Event starts in 2 hours! See you there 🎨',
          time: '30m ago',
          unreadCount: 0,
          avatar: null,
          isEvent: true,
          isOnline: false,
        ),
        _buildMessageTile(
          name: 'Coffee & Code Meetup',
          message: 'Thanks to everyone who joined today!',
          time: '2h ago',
          unreadCount: 0,
          avatar: null,
          isEvent: true,
          isOnline: false,
        ),
        _buildMessageTile(
          name: 'Free Tacos & Study',
          message: 'Don\'t forget to bring your textbooks!',
          time: '1d ago',
          unreadCount: 1,
          avatar: null,
          isEvent: true,
          isOnline: false,
        ),
      ],
    );
  }

  Widget _buildMessageTile({
    required String name,
    required String message,
    required String time,
    required int unreadCount,
    String? avatar,
    bool isOnline = false,
    bool isGroup = false,
    bool isEvent = false,
    bool isSystem = false,
    int? memberCount,
  }) {
    return GlassContainer(
      margin: const EdgeInsets.only(bottom: 8),
      onTap: () {
        _openChat(name, avatar, isGroup: isGroup, isEvent: isEvent);
      },
      child: ListTile(
        leading: Stack(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.primaryColor.withOpacity(0.1),
              backgroundImage: avatar != null ? NetworkImage(avatar) : null,
              child: avatar == null
                  ? Icon(
                      isGroup
                          ? Icons.group
                          : isEvent
                              ? Icons.event
                              : isSystem
                                  ? Icons.notifications
                                  : Icons.person,
                      color: AppColors.primaryColor,
                      size: isGroup || isEvent ? 24 : 28,
                    )
                  : null,
            ),
            if (isOnline && !isGroup && !isEvent && !isSystem)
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
            if (isGroup && memberCount != null)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1),
                  ),
                  child: Text(
                    memberCount.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                name,
                style: AppTheme.blackTextStyle.copyWith(
                  fontWeight: unreadCount > 0 ? AppTheme.semiBold : AppTheme.medium,
                  fontSize: 16,
                ),
              ),
            ),
            Text(
              time,
              style: AppTheme.greyTextStyle.copyWith(
                fontSize: 12,
                color: unreadCount > 0 ? AppColors.primaryColor : Colors.grey,
              ),
            ),
          ],
        ),
        subtitle: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: AppTheme.greyTextStyle.copyWith(
                  fontSize: 14,
                  fontWeight: unreadCount > 0 ? AppTheme.medium : AppTheme.regular,
                  color: unreadCount > 0 ? AppColors.blackColor : Colors.grey,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (unreadCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  unreadCount > 99 ? '99+' : unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginPrompt() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.message_outlined,
            size: 64,
            color: Colors.grey,
          ),
          const SizedBox(height: 16),
          Text(
            'Please log in to view your messages',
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

  void _openChat(String name, String? avatar, {bool isGroup = false, bool isEvent = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatPage(
          name: name,
          avatar: avatar,
          isGroup: isGroup,
          isEvent: isEvent,
        ),
      ),
    );
  }

  void _startNewConversation() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Start New Conversation',
                  style: AppTheme.blackTextStyle.copyWith(
                    fontSize: 18,
                    fontWeight: AppTheme.semiBold,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    // TODO: Add list of users to start conversation with
                    const Center(child: Text('User list will be implemented here')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showOptionsMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.mark_as_unread),
              title: const Text('Mark All as Read'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement mark all as read
              },
            ),
            ListTile(
              leading: const Icon(Icons.archive),
              title: const Text('Archived Chats'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to archived chats
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Message Settings'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Navigate to message settings
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Individual Chat Page
class ChatPage extends StatefulWidget {
  final String name;
  final String? avatar;
  final bool isGroup;
  final bool isEvent;

  const ChatPage({
    Key? key,
    required this.name,
    this.avatar,
    this.isGroup = false,
    this.isEvent = false,
  }) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        backgroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: AppColors.blackColor),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primaryColor.withOpacity(0.1),
              backgroundImage: widget.avatar != null ? NetworkImage(widget.avatar!) : null,
              child: widget.avatar == null
                  ? Icon(
                      widget.isGroup
                          ? Icons.group
                          : widget.isEvent
                              ? Icons.event
                              : Icons.person,
                      color: AppColors.primaryColor,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.name,
                    style: AppTheme.blackTextStyle.copyWith(
                      fontSize: 16,
                      fontWeight: AppTheme.semiBold,
                    ),
                  ),
                  if (!widget.isEvent)
                    Text(
                      widget.isGroup ? 'Group chat' : 'Online',
                      style: AppTheme.greyTextStyle.copyWith(fontSize: 12),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.videocam, color: AppColors.blackColor),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.call, color: AppColors.blackColor),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert, color: AppColors.blackColor),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              children: [
                // Sample messages - replace with real chat messages
                _buildMessage('Hey there! How are you doing?', false, DateTime.now().subtract(const Duration(hours: 2))),
                _buildMessage('I\'m doing great! Are you coming to the event tonight?', true, DateTime.now().subtract(const Duration(hours: 1, minutes: 55))),
                _buildMessage('Yes! I\'m really excited about it 🎉', false, DateTime.now().subtract(const Duration(hours: 1, minutes: 50))),
                _buildMessage('Awesome! See you there!', true, DateTime.now().subtract(const Duration(minutes: 30))),
              ],
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessage(String text, bool isMe, DateTime timestamp) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isMe ? AppColors.primaryColor : Colors.grey[200],
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isMe ? 18 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 18),
                ),
              ),
              child: Text(
                text,
                style: TextStyle(
                  color: isMe ? Colors.white : AppColors.blackColor,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTimestamp(timestamp),
              style: AppTheme.greyTextStyle.copyWith(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey[300]!),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              // TODO: Add attachment functionality
            },
            icon: Icon(Icons.add, color: Colors.grey[600]),
          ),
          Expanded(
            child: TextField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Type a message...',
                hintStyle: AppTheme.greyTextStyle,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: _sendMessage,
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _sendMessage(_messageController.text),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.send,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _sendMessage(String text) {
    if (text.trim().isNotEmpty) {
      // TODO: Implement send message functionality
      _messageController.clear();
    }
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}
