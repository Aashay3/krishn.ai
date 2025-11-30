import 'package:flutter/material.dart';
import '../const/app_colors.dart';
import '../const/app_dimensions.dart';
import '../const/app_text_styles.dart';
import '../const/app_assets.dart';

class ChatScreen extends StatefulWidget {
  final String initialPrompt;

  const ChatScreen({
    super.key,
    required this.initialPrompt,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String _currentInput = '';

  @override
  void initState() {
    super.initState();
    // Add initial message from user
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(
            content: widget.initialPrompt,
            isUser: true,
          ));
        });
        // Simulate AI response
        _simulateAIResponse();
      }
    });
  }

  void _simulateAIResponse() {
    setState(() {
      _isLoading = true;
    });

    // Simulate AI thinking time
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(
            content:
                'Namaste! I am Krishna, here to guide you with divine wisdom. Your question touches upon the eternal quest for understanding. Let me share my insights...\n\nThis is a static response. In the production version, this will be replaced with actual AI responses from the Krishna AI API.',
            isUser: false,
          ));
          _isLoading = false;
        });
        _scrollToBottom();
      }
    });
  }

  void _sendMessage() {
    if (_currentInput.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a message'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _messages.add(ChatMessage(
        content: _currentInput,
        isUser: true,
      ));
      _messageController.clear();
      _currentInput = '';
    });

    _scrollToBottom();
    _simulateAIResponse();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: AppDimensions.animationNormal,
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _clearChat() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear Chat', style: AppTextStyles.titleMedium),
        content: Text(
          'Are you sure you want to clear the chat? This will clear all the context of the chat.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _messages.clear();
              });
              Navigator.pop(context);
            },
            child: const Text('Yes, Clear'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > AppDimensions.breakpointTablet;

    return Scaffold(
      body: Container(
        height: size.height,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppAssets.desktopBg),
            fit: isDesktop ? BoxFit.cover : BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              _buildAppBar(size),

              // Messages list
              Expanded(
                child: _buildMessagesList(isDesktop),
              ),

              // Loading indicator
              if (_isLoading) _buildLoadingIndicator(),

              // Input field
              _buildInputField(isDesktop),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(Size size) {
    return Container(
      height: 60,
      padding: AppDimensions.paddingSmall,
      decoration: BoxDecoration(
        color: AppColors.indigo.withValues(alpha: 0.1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back button with logo
          InkWell(
            onTap: () => Navigator.pop(context),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.indigo,
                    borderRadius: AppDimensions.borderRadiusMedium,
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: AppColors.white,
                    size: 18,
                  ),
                ),
                AppDimensions.horizontalSpaceSmall,
                Text(
                  'Krishna AI',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.indigo,
                  ),
                ),
              ],
            ),
          ),

          // Action buttons
          Row(
            children: [
              // Theme toggle (static for now)
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.light_mode),
                color: AppColors.grey700,
              ),
              // Clear chat
              IconButton(
                onPressed: _clearChat,
                icon: const Icon(Icons.refresh),
                color: AppColors.grey700,
              ),
              // Volume toggle (static for now)
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.volume_up),
                color: AppColors.grey700,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList(bool isDesktop) {
    if (_messages.isEmpty) {
      return Center(
        child: Text(
          'Start your conversation with Krishna',
          style: AppTextStyles.bodyLarge.copyWith(
            color: AppColors.grey500,
          ),
        ),
      );
    }

    return Container(
      width: isDesktop ? size.width * 0.5 : size.width,
      child: ListView.builder(
        controller: _scrollController,
        padding: AppDimensions.paddingMedium,
        itemCount: _messages.length,
        itemBuilder: (context, index) {
          return _buildMessageBubble(_messages[index]);
        },
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Padding(
      padding: EdgeInsets.only(
        left: message.isUser ? 50 : 0,
        right: message.isUser ? 0 : 50,
        top: AppDimensions.space8,
        bottom: AppDimensions.space8,
      ),
      child: Align(
        alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          padding: AppDimensions.paddingChatBubble,
          decoration: BoxDecoration(
            gradient: message.isUser
                ? AppColors.primaryGradient
                : null,
            color: message.isUser ? null : AppColors.aiMessageBackground,
            borderRadius: message.isUser
                ? AppDimensions.borderRadiusChatUser
                : AppDimensions.borderRadiusChatAi,
            border: Border.all(
              color: message.isUser ? Colors.transparent : AppColors.messageBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                message.content,
                style: AppTextStyles.chatAiMessage.copyWith(
                  color: message.isUser ? AppColors.white : AppColors.grey900,
                ),
              ),
              if (!message.isUser) ...[
                AppDimensions.verticalSpaceSmall,
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Copy button
                    InkWell(
                      onTap: () {
                        // Copy to clipboard
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Copied to clipboard'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        child: const Icon(
                          Icons.copy,
                          size: 16,
                          color: AppColors.grey600,
                        ),
                      ),
                    ),
                    AppDimensions.horizontalSpaceSmall,
                    // Share button
                    InkWell(
                      onTap: () {
                        // Share functionality
                      },
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        child: const Icon(
                          Icons.share,
                          size: 16,
                          color: AppColors.grey600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Padding(
      padding: AppDimensions.paddingSmall,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: AppDimensions.paddingMedium,
          decoration: BoxDecoration(
            color: AppColors.aiMessageBackground,
            borderRadius: AppDimensions.borderRadiusChatAi,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: AppDimensions.loadingIndicatorSize,
                height: AppDimensions.loadingIndicatorSize,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.indigo,
                ),
              ),
              AppDimensions.horizontalSpaceSmall,
              Text(
                'Krishna is thinking...',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.grey600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField(bool isDesktop) {
    return Container(
      padding: AppDimensions.paddingSmall,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.9),
        border: Border(
          top: BorderSide(
            color: AppColors.grey300,
            width: AppDimensions.borderWidthThin,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              maxLines: isDesktop ? 1 : 3,
              minLines: 1,
              onSubmitted: (_) => _sendMessage(),
              onChanged: (value) {
                setState(() {
                  _currentInput = value;
                });
              },
              style: AppTextStyles.chatInputText,
              decoration: InputDecoration(
                hintText: 'Start typing your response...',
                hintStyle: AppTextStyles.chatInputHint,
                border: OutlineInputBorder(
                  borderRadius: AppDimensions.borderRadiusMedium,
                  borderSide: const BorderSide(color: AppColors.grey300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppDimensions.borderRadiusMedium,
                  borderSide: const BorderSide(color: AppColors.grey300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: AppDimensions.borderRadiusMedium,
                  borderSide: const BorderSide(
                    color: AppColors.indigo,
                    width: AppDimensions.borderWidthMedium,
                  ),
                ),
                contentPadding: AppDimensions.paddingChatInput,
              ),
            ),
          ),
          AppDimensions.horizontalSpaceSmall,
          // Send button
          InkWell(
            onTap: _sendMessage,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: AppDimensions.borderRadiusMedium,
              ),
              child: const Icon(
                Icons.send,
                color: AppColors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Size get size => MediaQuery.of(context).size;
}

class ChatMessage {
  final String content;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.content,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}
