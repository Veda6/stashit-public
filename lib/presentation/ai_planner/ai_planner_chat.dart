// lib/presentation/ai_planner/ai_planner_chat.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';

import '../../core/app_export.dart';
import '../../services/api_service.dart';
import './models/chat_message.dart';
import './widgets/chat_message_bubble.dart';
import './widgets/quick_action_chips.dart';
import './widgets/plan_detail_sheet.dart';

class AIPlannerChat extends StatefulWidget {
  const AIPlannerChat({Key? key}) : super(key: key);

  @override
  State<AIPlannerChat> createState() => _AIPlannerChatState();
}

class _AIPlannerChatState extends State<AIPlannerChat> with TickerProviderStateMixin {
  final ApiService _apiService = ApiService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  late TabController _tabController;

  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _conversationId;
  int _currentTabIndex = 3; // AI Chat tab index

  // User location
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex: 3);
    _initializeChat();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _initializeChat() async {
    // Generate a local conversation ID for now
    // The backend can create a proper one when first message is sent
    _conversationId = const Uuid().v4();

    // Add welcome message
    setState(() {
      _messages.add(ChatMessage(
        id: const Uuid().v4(),
        content:
            "Hi! I'm your personal trip planner. 🌟\n\nI've analyzed your saved places and I'm ready to help you plan something amazing!\n\nWhat would you like to do?",
        type: MessageType.assistant,
      ));
    });
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }

      if (permission == LocationPermission.deniedForever) return;

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  Future<void> _sendMessage(String text, {Map<String, dynamic>? additionalPreferences}) async {
    if (text.trim().isEmpty) return;

    final userMessageId = const Uuid().v4();

    // Add user message
    setState(() {
      _messages.add(ChatMessage(
        id: userMessageId,
        content: text.trim(),
        type: MessageType.user,
        status: MessageStatus.sent,
      ));
      _isLoading = true;
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      // Build preferences map with location and any additional preferences
      final preferences = <String, dynamic>{
        if (_latitude != null) 'latitude': _latitude,
        if (_longitude != null) 'longitude': _longitude,
        ...?additionalPreferences,
      };

      final response = await _apiService.sendPlannerMessage(
        message: text.trim(),
        conversationId: _conversationId!,
        preferences: preferences.isNotEmpty ? preferences : null,
      );

      final assistantMessage = _parseAIResponse(response);

      setState(() {
        _messages.add(assistantMessage);
        _isLoading = false;
      });

      _scrollToBottom();
    } catch (e) {
      setState(() {
        _isLoading = false;
        // Add error message
        _messages.add(ChatMessage(
          id: const Uuid().v4(),
          content: "Sorry, I couldn't process your request. Please try again.",
          type: MessageType.assistant,
          status: MessageStatus.error,
        ));
      });
      print('Error sending message: $e');
    }
  }

  ChatMessage _parseAIResponse(Map<String, dynamic> response) {
    final messageId = const Uuid().v4();
    final content = response['message'] as String? ?? '';

    // Check if response contains a plan
    TripPlan? plan;
    if (response['plan'] != null) {
      plan = TripPlan.fromJson(response['plan'] as Map<String, dynamic>);
    }

    return ChatMessage(
      id: messageId,
      content: content,
      type: MessageType.assistant,
      status: MessageStatus.sent,
      plan: plan,
    );
  }

  void _onQuickActionTap(QuickAction action) {
    HapticFeedback.lightImpact();
    _sendMessage(action.prompt, additionalPreferences: action.defaultPreferences);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showPlanDetails(TripPlan plan) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PlanDetailSheet(
        plan: plan,
        onViewMap: () {
          Navigator.pop(context);
          _navigateToMapWithPlan(plan);
        },
        onSavePlan: () => _savePlan(plan),
        onActivityTap: (activity) {
          // Navigate to content detail if it's from saved content
          if (activity.savedContentId != null) {
            Navigator.pop(context);
            Navigator.pushNamed(
              context,
              AppRoutes.contentDetailView,
              arguments: {'id': activity.savedContentId},
            );
          }
        },
      ),
    );
  }

  void _navigateToMapWithPlan(TripPlan plan) {
    // TODO: Navigate to explore map with plan route highlighted
    Navigator.pushReplacementNamed(context, AppRoutes.exploreMap);
  }

  Future<void> _savePlan(TripPlan plan) async {
    try {
      await _apiService.savePlan(plan.toJson());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Plan saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save plan'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _startNewConversation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Start New Conversation?'),
        content: Text('This will clear the current conversation.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _messages.clear();
                _conversationId = const Uuid().v4();
              });
              _initializeChat();
            },
            child: Text('Start New'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            // Chat content
            Expanded(
              child: _messages.isEmpty ? _buildEmptyState() : _buildChatList(),
            ),
            // Input area
            _buildInputArea(),
            // Bottom navigation
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.scaffoldBackgroundColor,
        border: Border(
          bottom: BorderSide(
            color: AppTheme.getBorderColor(true),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Logo
          Image.asset(
            'assets/icons/1024.png',
            width: 36,
            height: 36,
          ),
          SizedBox(width: 2.w),
          // Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Planner',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Your personal trip assistant',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          // New conversation button
          IconButton(
            onPressed: _startNewConversation,
            icon: Icon(
              Icons.add_comment_outlined,
              color: AppTheme.lightTheme.colorScheme.primary,
            ),
            tooltip: 'New Conversation',
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_awesome,
              size: 60,
              color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.5),
            ),
            SizedBox(height: 2.h),
            Text(
              'Start a Conversation',
              style: AppTheme.lightTheme.textTheme.titleLarge,
            ),
            SizedBox(height: 1.h),
            Text(
              'Ask me to plan your weekend, dinner night, or any adventure!',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatList() {
    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.only(top: 2.h, bottom: 2.h),
      itemCount: _messages.length + (_showQuickActions ? 1 : 0) + (_isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        // Quick actions after welcome message
        if (_showQuickActions && index == 1) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            child: QuickActionChips(
              actions: defaultQuickActions,
              onActionTap: _onQuickActionTap,
            ),
          );
        }

        // Adjust index for quick actions
        final messageIndex = _showQuickActions && index > 1 ? index - 1 : index;

        // Loading indicator
        if (_isLoading && messageIndex >= _messages.length) {
          return _buildTypingIndicator();
        }

        if (messageIndex >= _messages.length) return const SizedBox();

        final message = _messages[messageIndex];
        return ChatMessageBubble(
          message: message,
          onPlanTap: message.plan != null ? () => _showPlanDetails(message.plan!) : null,
          onSavePlan: message.plan != null ? (_) => _savePlan(message.plan!) : null,
        );
      },
    );
  }

  bool get _showQuickActions {
    // Show quick actions only after welcome message and before user sends anything
    return _messages.length == 1 && _messages.first.type == MessageType.assistant;
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.lightTheme.colorScheme.primary,
                  AppTheme.lightTheme.colorScheme.secondary,
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(Icons.auto_awesome, color: Colors.white, size: 20),
            ),
          ),
          SizedBox(width: 2.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDot(0),
                SizedBox(width: 1.w),
                _buildDot(1),
                SizedBox(width: 1.w),
                _buildDot(2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 600),
      builder: (context, value, child) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.primary.withValues(
              alpha: 0.3 + (0.7 * ((value + index * 0.3) % 1)),
            ),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: AppTheme.getBorderColor(true),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppTheme.getBorderColor(true),
                ),
              ),
              child: TextField(
                controller: _messageController,
                focusNode: _focusNode,
                textInputAction: TextInputAction.send,
                onSubmitted: _sendMessage,
                decoration: InputDecoration(
                  hintText: 'Ask me to plan something...',
                  hintStyle: TextStyle(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 4.w,
                    vertical: 1.5.h,
                  ),
                ),
                maxLines: 4,
                minLines: 1,
              ),
            ),
          ),
          SizedBox(width: 2.w),
          GestureDetector(
            onTap: () => _sendMessage(_messageController.text),
            child: Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.scaffoldBackgroundColor,
          border: Border(
            top: BorderSide(
              color: AppTheme.getBorderColor(true),
              width: 1,
            ),
          ),
        ),
        child: TabBar(
          controller: _tabController,
          onTap: (index) {
            setState(() => _currentTabIndex = index);
            if (index == 0) {
              Navigator.pushReplacementNamed(context, AppRoutes.homeFeed);
            } else if (index == 1) {
              Navigator.pushReplacementNamed(context, AppRoutes.favorites);
            } else if (index == 2) {
              Navigator.pushReplacementNamed(context, AppRoutes.exploreMap);
            } else if (index == 3) {
              // Already on AI Planner
            }
          },
          tabs: [
            Tab(
              icon: CustomIconWidget(
                iconName: 'home',
                color: _currentTabIndex == 0 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Home',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'favorite',
                color: _currentTabIndex == 1 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Favorites',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'map',
                color: _currentTabIndex == 2 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Explore',
            ),
            Tab(
              icon: Icon(
                Icons.auto_awesome,
                color: _currentTabIndex == 3 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'AI Plan',
            ),
          ],
          labelColor: AppTheme.lightTheme.colorScheme.primary,
          unselectedLabelColor: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          indicatorColor: AppTheme.lightTheme.colorScheme.primary,
          labelStyle: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: AppTheme.lightTheme.textTheme.labelSmall,
        ),
      ),
    );
  }
}
