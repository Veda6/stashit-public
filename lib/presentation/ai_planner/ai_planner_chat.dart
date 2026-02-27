// lib/presentation/ai_planner/ai_planner_chat.dart

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:sizer/sizer.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_export.dart';
import '../../services/api_service.dart';
import '../../services/ai_planner_storage.dart';
import '../../models/plan.dart';
import './models/chat_message.dart';
import './widgets/chat_message_bubble.dart';
import './widgets/quick_action_chips.dart';
import './widgets/plan_detail_sheet.dart';

// Storage keys for persistence - using same keys as AIPlannerStorage
const String _kMessagesKey = 'ai_planner_messages';
const String _kConversationIdKey = 'ai_planner_conversation_id';
const String _kChatSessionIdKey = 'ai_planner_chat_session_id';

class AIPlannerChat extends StatefulWidget {
  const AIPlannerChat({Key? key}) : super(key: key);

  @override
  State<AIPlannerChat> createState() => _AIPlannerChatState();
}

class _AIPlannerChatState extends State<AIPlannerChat> with TickerProviderStateMixin, WidgetsBindingObserver {
  final ApiService _apiService = ApiService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  late TabController _tabController;
  late StreamSubscription _intentDataStreamSubscription;

  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _conversationId;
  String? _chatSessionId;  // Session ID for maintaining conversation context
  int _currentTabIndex = 4; // AI Chat tab index

  // User location
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabController = TabController(length: 5, vsync: this, initialIndex: 4);
    _initializeChat();
    _getCurrentLocation();

    ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> value) {
      if (value.isNotEmpty) _handleSharedMedia(value);
    });
    _intentDataStreamSubscription = ReceiveSharingIntent.instance.getMediaStream().listen((List<SharedMediaFile> value) {
      if (value.isNotEmpty) _handleSharedMedia(value);
    }, onError: (err) {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // Save messages before disposing
    _saveMessagesSync();
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    _tabController.dispose();
    _intentDataStreamSubscription.cancel();
    super.dispose();
  }

  void _handleSharedMedia(List<SharedMediaFile> sharedFiles) {
    if (sharedFiles.isEmpty) return;
    final firstFile = sharedFiles.first;
    final Map<String, String> routeArguments = {};
    if (firstFile.type == SharedMediaType.text || firstFile.type == SharedMediaType.url) {
      if (firstFile.path.isNotEmpty) routeArguments["url"] = firstFile.path;
    } else if (firstFile.type == SharedMediaType.image || firstFile.type == SharedMediaType.video || firstFile.type == SharedMediaType.file) {
      if (firstFile.path.isNotEmpty) routeArguments["filePath"] = firstFile.path;
    }
    if (routeArguments.isNotEmpty) {
      ReceiveSharingIntent.instance.reset();
      Navigator.of(context).pushNamed(AppRoutes.shareExtensionInterface, arguments: routeArguments);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Save messages when app goes to background or is paused
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive || state == AppLifecycleState.detached) {
      _saveMessagesSync();
    }
  }

  /// Synchronous save for dispose - uses a fire-and-forget approach
  void _saveMessagesSync() {
    if (_messages.isNotEmpty) {
      _saveMessages();
    }
  }

  Future<void> _initializeChat() async {
    // Try to load saved messages first
    final hasMessages = await _loadMessages();

    if (!hasMessages) {
      // No saved messages, start fresh with welcome message
      _conversationId = const Uuid().v4();
      _chatSessionId = const Uuid().v4();
      await _saveConversationId();

      setState(() {
        _messages.add(ChatMessage(
          id: const Uuid().v4(),
          content:
              "Hi! I'm Sevy, your personal planner. 🌟\n\nI've analyzed your saved content and I'm ready to help you plan something amazing!\n\nWhat would you like to do?",
          type: MessageType.assistant,
        ));
      });
      await _saveMessages();
    }
  }

  /// Load messages from SharedPreferences
  Future<bool> _loadMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final messagesJson = prefs.getString(_kMessagesKey);
      final savedConversationId = prefs.getString(_kConversationIdKey);
      final savedChatSessionId = prefs.getString(_kChatSessionIdKey);

      if (messagesJson != null && messagesJson.isNotEmpty) {
        final loadedMessages = ChatMessage.deserializeMessages(messagesJson);
        if (loadedMessages.isNotEmpty) {
          // Debug: Log loaded messages with plan info
          for (final msg in loadedMessages) {
            if (msg.plan != null) {
              print('Loaded message with plan: ${msg.plan!.title}, blocks: ${msg.plan!.blocks.length}');
            }
          }
          setState(() {
            _messages = loadedMessages;
            _conversationId = savedConversationId ?? const Uuid().v4();
            _chatSessionId = savedChatSessionId ?? const Uuid().v4();
          });
          // Scroll to bottom after loading
          WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
          return true;
        }
      }
    } catch (e) {
      print('Error loading messages: $e');
    }
    return false;
  }

  /// Save messages to SharedPreferences
  Future<void> _saveMessages() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final messagesJson = ChatMessage.serializeMessages(_messages);
      await prefs.setString(_kMessagesKey, messagesJson);
      // Also save conversation ID and chat session ID
      if (_conversationId != null) {
        await prefs.setString(_kConversationIdKey, _conversationId!);
      }
      if (_chatSessionId != null) {
        await prefs.setString(_kChatSessionIdKey, _chatSessionId!);
      }
    } catch (e) {
      print('Error saving messages: $e');
    }
  }

  /// Save conversation ID and chat session ID
  Future<void> _saveConversationId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_conversationId != null) {
        await prefs.setString(_kConversationIdKey, _conversationId!);
      }
      if (_chatSessionId != null) {
        await prefs.setString(_kChatSessionIdKey, _chatSessionId!);
      }
    } catch (e) {
      print('Error saving conversation ID: $e');
    }
  }

  /// Clear all saved messages (called on new chat or logout)
  Future<void> _clearSavedMessages() async {
    await AIPlannerStorage.clearAll();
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

    // Save after adding user message
    await _saveMessages();

    _messageController.clear();
    _scrollToBottom();

    try {
      // Build preferences map with location and any additional preferences
      final preferences = <String, dynamic>{
        if(_latitude != null && _longitude != null)    'USER CURRENT LOCATION': "$_latitude,$_longitude",
        ...?additionalPreferences,
      };

      final response = await _apiService.sendPlannerMessage(
        message: text.trim(),
        conversationId: _conversationId!,
        chatSessionId: _chatSessionId,
        preferences: preferences.isNotEmpty ? preferences : null,
      );

      // Update chatSessionId from response if provided (backend may create/return one)
      if (response['chatSessionId'] != null) {
        _chatSessionId = response['chatSessionId'] as String;
        await _saveConversationId();
      }

      final assistantMessage = _parseAIResponse(response);

      setState(() {
        _messages.add(assistantMessage);
        _isLoading = false;
      });

      // Save after adding assistant response
      await _saveMessages();

      _scrollToBottom();
    } catch (e, stackTrace) {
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
      // Save error message too
      await _saveMessages();
      print('❌ Error sending message: $e');
      print('Stack trace: $stackTrace');
    }
  }

  ChatMessage _parseAIResponse(Map<String, dynamic> response) {
    final messageId = const Uuid().v4();

    print('=== PARSE AI RESPONSE DEBUG ===');
    print('Response keys: ${response.keys.toList()}');

    // Extract the message safely - handle different types
    String content = '';
    final rawMessage = response['message'] ?? response['text'] ?? response['content'];
    if (rawMessage is String) {
      content = rawMessage;
    } else if (rawMessage != null) {
      content = rawMessage.toString();
    }
    print('Extracted content (${content.length} chars): ${content.substring(0, content.length > 100 ? 100 : content.length)}...');

    Plan? plan;

    // First check if response already has a properly parsed plan object
    if (response['plan'] != null) {
      try {
        final rawPlan = response['plan'];
        if (rawPlan is Map<String, dynamic>) {
          plan = Plan.fromJson(rawPlan);
          print('✅ Parsed plan from response["plan"] (Map<String,dynamic>): ${plan.title}, blocks: ${plan.blocks.length}');
        } else if (rawPlan is Map) {
          plan = Plan.fromJson(Map<String, dynamic>.from(rawPlan));
          print('✅ Parsed plan from response["plan"] (Map cast): ${plan.title}, blocks: ${plan.blocks.length}');
        } else if (rawPlan is String) {
          // Backend might send plan as a JSON string
          try {
            final parsedPlan = jsonDecode(rawPlan);
            if (parsedPlan is Map<String, dynamic>) {
              plan = Plan.fromJson(parsedPlan);
            } else if (parsedPlan is Map) {
              plan = Plan.fromJson(Map<String, dynamic>.from(parsedPlan));
            }
            if (plan != null) {
              print('✅ Parsed plan from response["plan"] (JSON String): ${plan.title}, blocks: ${plan.blocks.length}');
            }
          } catch (e2) {
            print('❌ Error parsing plan string: $e2');
          }
        } else {
          print('⚠️ response["plan"] is type: ${rawPlan.runtimeType}, not a Map or String');
        }
      } catch (e) {
        print('❌ Error parsing plan from response["plan"]: $e');
      }
    } else {
      print('⚠️ response["plan"] is null');
    }

    // Additional fallback: if plan is still null and content is raw JSON starting with {
    if (plan == null && content.trim().startsWith('{') && content.contains('"plan"')) {
      try {
        final rawJson = jsonDecode(content.trim()) as Map<String, dynamic>;
        if (rawJson['plan'] != null) {
          final planJson = rawJson['plan'];
          if (planJson is Map<String, dynamic>) {
            plan = Plan.fromJson(planJson);
          } else if (planJson is Map) {
            plan = Plan.fromJson(Map<String, dynamic>.from(planJson));
          }
          if (plan != null) {
            print('✅ Parsed plan from raw JSON content: ${plan.title}, blocks: ${plan.blocks.length}');
            content = rawJson['message']?.toString() ?? "I've created a plan for you! 🎉";
          }
        }
      } catch (e) {
        print('❌ Error parsing raw JSON content: $e');
      }
    }

    // Check if content contains embedded JSON (common with Gemini responses)
    // Patterns to detect:
    // 1. ```json followed by JSON
    // 2. ``` followed by json on next line
    // 3. Raw JSON with "message" and "plan" keys
    final hasJsonCodeBlock =
        content.contains('```json') || content.contains('```\njson') || content.contains('`json') || RegExp(r'```\s*\n?\s*\{').hasMatch(content);
    final hasEmbeddedJson = content.contains('"plan"') && content.contains('"message"');

    if (hasJsonCodeBlock || hasEmbeddedJson) {
      try {
        String textBeforeJson = '';
        String jsonStr = content;

        // Find where JSON starts - look for ``` or direct { after "message" key
        int jsonStartIndex = -1;

        // Try different patterns
        if (content.contains('```json')) {
          jsonStartIndex = content.indexOf('```json');
        } else if (content.contains('```\njson')) {
          jsonStartIndex = content.indexOf('```\njson');
        } else if (content.contains('`json')) {
          jsonStartIndex = content.indexOf('`json');
        } else {
          // Look for ``` followed by { (possibly with whitespace)
          final match = RegExp(r'```\s*\n?\s*\{').firstMatch(content);
          if (match != null) {
            jsonStartIndex = match.start;
          }
        }

        if (jsonStartIndex > 0) {
          textBeforeJson = content.substring(0, jsonStartIndex).trim();
          jsonStr = content.substring(jsonStartIndex);
        }

        // Clean up JSON string - remove all markdown code block markers
        jsonStr = jsonStr.replaceAll('```json', '').replaceAll('`json', '').replaceAll('```', '').trim();

        // Find the outermost JSON object
        int braceCount = 0;
        int jsonStart = -1;
        int jsonEnd = -1;

        for (int i = 0; i < jsonStr.length; i++) {
          if (jsonStr[i] == '{') {
            if (jsonStart == -1) jsonStart = i;
            braceCount++;
          } else if (jsonStr[i] == '}') {
            braceCount--;
            if (braceCount == 0 && jsonStart != -1) {
              jsonEnd = i + 1;
              break;
            }
          }
        }

        if (jsonStart != -1 && jsonEnd != -1) {
          jsonStr = jsonStr.substring(jsonStart, jsonEnd);

          // Parse the JSON
          final parsedJson = jsonDecode(jsonStr) as Map<String, dynamic>;

          // Extract message from parsed JSON
          if (parsedJson['message'] != null) {
            // Use the message from inside JSON, or text before if more descriptive
            final jsonMessage = parsedJson['message'] as String;
            if (textBeforeJson.isNotEmpty && textBeforeJson.length > 20) {
              content = textBeforeJson;
            } else {
              content = jsonMessage;
            }
          } else if (textBeforeJson.isNotEmpty) {
            content = textBeforeJson;
          } else {
            content = "I've created a plan for you! 🎉";
          }

          // Extract plan from parsed JSON if not already parsed
          if (plan == null && parsedJson['plan'] != null) {
            try {
              final planJson = parsedJson['plan'];
              if (planJson is Map<String, dynamic>) {
                plan = Plan.fromJson(planJson);
              } else if (planJson is Map) {
                plan = Plan.fromJson(Map<String, dynamic>.from(planJson));
              }
              if (plan != null) {
                print('✅ Parsed plan from embedded JSON: ${plan.title}, blocks: ${plan.blocks.length}');
              }
            } catch (e) {
              print('❌ Error parsing plan from embedded JSON: $e');
            }
          }
        }
      } catch (e) {
        print('Error parsing embedded JSON: $e');
        // If parsing fails, try to at least show text before JSON
        if (content.contains('```')) {
          final parts = content.split('```');
          if (parts.isNotEmpty && parts[0].trim().isNotEmpty) {
            content = parts[0].trim();
          } else {
            content = "I've prepared something for you! ✨";
          }
        }
      }
    }

    // Final fallback - if content still contains raw JSON markers
    if (content.contains('"plan":') || content.contains('"message":') || content.contains('```') || content.trim().startsWith('{')) {
      content = plan != null ? "Here's your plan! Tap below to see all the details. 🎉" : "I've got some suggestions for you! ✨";
    }

    // If content is empty but we have a plan, create a friendly message
    if (content.trim().isEmpty && plan != null) {
      content = "I've created a plan for you! Tap below to see the details. 🎉";
    }

    print('=== FINAL PARSE RESULT ===');
    print('Content: ${content.substring(0, content.length > 80 ? 80 : content.length)}');
    print('Plan: ${plan != null ? "✅ ${plan.title} (${plan.blocks.length} blocks)" : "❌ null"}');
    print('==========================');

    return ChatMessage(
      id: messageId,
      content: content,
      type: MessageType.assistant,
      status: MessageStatus.sent,
      plan: plan,
    );
  }

  void _onQuickActionTap(ChatQuickAction action) {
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

  void _showPlanDetails(Plan plan) {
    print('=== PLAN DETAILS DEBUG ===');
    print('Plan title: ${plan.title}');
    print('Plan type: ${plan.planType}');
    print('Plan description: ${plan.description}');
    print('Total blocks: ${plan.blocks.length}');
    print('Activity blocks: ${plan.activityBlocks.length}');
    print('Unique dates: ${plan.uniqueDates}');

    for (int i = 0; i < plan.blocks.length; i++) {
      final block = plan.blocks[i];
      print('Block $i: type=${block.blockType}, seq=${block.sequence}, instruction=${block.instruction}');
      print('  - mediaContentId: ${block.mediaContentId}');
      print('  - mediaContent: ${block.mediaContent != null ? "EXISTS (${block.mediaContent!.title})" : "NULL"}');
      print('  - timeSlot: ${block.timeSlot?.startTime}');
    }
    print('=========================');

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
        onMediaContentTap: (mediaContent) {
          // Navigate to content detail - the sheet will close itself
          // Just push the new route, don't pop here (sheet already pops itself)
          Navigator.pushNamed(
            context,
            AppRoutes.contentDetailView,
            arguments: mediaContent,
          );
        },
      ),
    );
  }

  void _navigateToMapWithPlan(Plan plan) {
    // TODO: Navigate to explore map with plan route highlighted
    Navigator.pushReplacementNamed(context, AppRoutes.exploreMap);
  }

  Future<void> _savePlan(Plan plan) async {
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
            onPressed: () async {
              Navigator.pop(context);
              // Clear saved messages
              await _clearSavedMessages();
              setState(() {
                _messages.clear();
                _conversationId = const Uuid().v4();
                _chatSessionId = const Uuid().v4();
              });
              // Reinitialize with welcome message
              setState(() {
                _messages.add(ChatMessage(
                  id: const Uuid().v4(),
                  content:
                      "Hi! I'm Sevy, your personal planner. 🌟\n\nI've analyzed your saved content and I'm ready to help you plan something amazing!\n\nWhat would you like to do?",
                  type: MessageType.assistant,
                ));
              });
              await _saveMessages();
              await _saveConversationId();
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
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/icons/logo.png',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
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
                    child: Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                  );
                },
              ),
            ),
          ),
          SizedBox(width: 2.w),
          // Title
          Expanded(
            child: Text(
              'Sevy AI Planner',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            child: Image.asset(
              'assets/icons/logo.png',
              width: 40,
              height: 40,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.lightTheme.colorScheme.primary,
                        AppTheme.lightTheme.colorScheme.secondary,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                );
              },
            ),
          ),
          SizedBox(width: 2.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _AnimatedThinkingDots(),
                  ],
                ),
                SizedBox(height: 0.5.h),
                _AnimatedThinkingText(),
              ],
            ),
          ),
        ],
      ),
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
          onTap: (index) async {
            setState(() => _currentTabIndex = index);
            // Save messages before navigating away
            await _saveMessages();
            if (index == 0) {
              Navigator.pushReplacementNamed(context, AppRoutes.homeFeed);
            } else if (index == 1) {
              Navigator.pushReplacementNamed(context, AppRoutes.reels);
            } else if (index == 2) {
              Navigator.pushReplacementNamed(context, AppRoutes.favorites);
            } else if (index == 3) {
              Navigator.pushReplacementNamed(context, AppRoutes.exploreMap);
            } else if (index == 4) {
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
              icon: Icon(
                Icons.play_circle_outline_rounded,
                color: _currentTabIndex == 1 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Reels',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'favorite',
                color: _currentTabIndex == 2 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Favs',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'map',
                color: _currentTabIndex == 3 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Explore',
            ),
            Tab(
              icon: Icon(
                Icons.auto_awesome,
                color: _currentTabIndex == 4 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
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

/// Animated bouncing dots for the thinking indicator
class _AnimatedThinkingDots extends StatefulWidget {
  @override
  State<_AnimatedThinkingDots> createState() => _AnimatedThinkingDotsState();
}

class _AnimatedThinkingDotsState extends State<_AnimatedThinkingDots> with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      3,
      (index) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400),
      ),
    );

    _animations = _controllers.map((controller) {
      return Tween<double>(begin: 0, end: -8).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeInOut),
      );
    }).toList();

    // Start animations with staggered delays
    for (int i = 0; i < _controllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 150), () {
        if (mounted) {
          _controllers[i].repeat(reverse: true);
        }
      });
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _animations[index],
          builder: (context, child) {
            return Container(
              margin: EdgeInsets.symmetric(horizontal: 2),
              child: Transform.translate(
                offset: Offset(0, _animations[index].value),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.lightTheme.colorScheme.primary,
                        AppTheme.lightTheme.colorScheme.secondary,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}

/// Animated text that cycles through fun thinking messages
class _AnimatedThinkingText extends StatefulWidget {
  @override
  State<_AnimatedThinkingText> createState() => _AnimatedThinkingTextState();
}

class _AnimatedThinkingTextState extends State<_AnimatedThinkingText> {
  final List<String> _thinkingMessages = [
    "Thinking... 🤔",
    "Checking your saved places... 📍",
    "Finding the best options... ✨",
    "Almost there... 🚀",
    "Creating something amazing... 🎨",
    "Analyzing preferences... 🔍",
  ];

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _startTextCycle();
  }

  void _startTextCycle() {
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % _thinkingMessages.length;
        });
        _startTextCycle();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text(
        _thinkingMessages[_currentIndex],
        key: ValueKey<int>(_currentIndex),
        style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}
