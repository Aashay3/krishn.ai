import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../const/app_assets.dart';
import '../const/app_colors.dart';
import '../const/app_dimensions.dart';
import '../providers/chat_provider.dart';
import '../providers/auth_provider.dart';
import '../models/chat_message.dart';
import '../models/conversation.dart';
import 'contribution_screen.dart';

class ChatScreenIntegrated extends StatefulWidget {
  final String initialPrompt;

  const ChatScreenIntegrated({super.key, required this.initialPrompt});

  @override
  State<ChatScreenIntegrated> createState() => _ChatScreenIntegratedState();
}

class _ChatScreenIntegratedState extends State<ChatScreenIntegrated>
    with TickerProviderStateMixin {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _currentInput = '';
  bool _isInitialized = false;

  // Voice recording
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  bool _speechAvailable = false;

  // Animation controllers for feather background
  late AnimationController _waveController;
  late AnimationController _breatheController;
  late Animation<double> _waveAnimation;
  late Animation<double> _breatheAnimation;

  // Typing indicator animation
  late AnimationController _typingController;
  late Animation<double> _typingAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _initSpeech();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Sync user name from AuthProvider to ChatProvider for personalized responses
      final authProvider = context.read<AuthProvider>();
      final chatProvider = context.read<ChatProvider>();
      chatProvider.setUserName(authProvider.userName);

      if (!_isInitialized && widget.initialPrompt.isNotEmpty) {
        // Start a new conversation when coming from home with a new question
        chatProvider.startNewConversation().then((_) {
          _sendInitialMessage();
        });
        _isInitialized = true;
      }
    });
  }

  /// Initialize speech recognition
  Future<void> _initSpeech() async {
    _speechAvailable = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          setState(() => _isListening = false);
        }
      },
      onError: (error) {
        setState(() => _isListening = false);
        debugPrint('Speech error: $error');
      },
    );
    setState(() {});
  }

  /// Start or stop voice recording
  void _toggleListening() async {
    if (!_speechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Speech recognition not available',
            style: TextStyle(fontFamily: 'Satoshi'),
          ),
          backgroundColor: Colors.red.withValues(alpha: 0.9),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
    } else {
      setState(() => _isListening = true);
      await _speech.listen(
        onResult: (result) {
          setState(() {
            _messageController.text = result.recognizedWords;
            _currentInput = result.recognizedWords;
          });
          // Auto-send when speech is final
          if (result.finalResult && result.recognizedWords.isNotEmpty) {
            _sendVoiceMessage();
          }
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        localeId: 'en_US',
      );
    }
  }

  /// Send message from voice input
  void _sendVoiceMessage() {
    if (_currentInput.trim().isEmpty) return;

    final chatProvider = context.read<ChatProvider>();
    chatProvider.sendMessage(_currentInput, isVoice: true);

    setState(() {
      _messageController.clear();
      _currentInput = '';
      _isListening = false;
    });

    _scrollToBottom();
  }

  void _initAnimations() {
    // Wave animation for wind effect
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );
    _waveAnimation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.linear),
    );
    _waveController.repeat();

    // Breathing animation for subtle scale
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    _breatheAnimation = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _breatheController, curve: Curves.easeInOut),
    );
    _breatheController.repeat(reverse: true);

    // Typing indicator animation
    _typingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _typingAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _typingController, curve: Curves.easeInOut),
    );
    _typingController.repeat();
  }

  void _sendInitialMessage() {
    if (widget.initialPrompt.trim().isEmpty) return;

    final chatProvider = context.read<ChatProvider>();
    chatProvider.sendMessage(widget.initialPrompt);

    // Scroll to bottom after message is added
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _scrollToBottom();
      }
    });
  }

  void _sendMessage() {
    if (_currentInput.trim().isEmpty) return;

    final chatProvider = context.read<ChatProvider>();
    chatProvider.sendMessage(_currentInput);

    setState(() {
      _messageController.clear();
      _currentInput = '';
    });

    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0, // Since list is reversed, 0 is the bottom
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Copied to clipboard',
          style: TextStyle(fontFamily: 'Satoshi'),
        ),
        backgroundColor: AppColors.krishnaGreen.withValues(alpha: 0.9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _shareMessage(ChatMessage aiMessage) {
    // Find the corresponding user question (the message right after this AI response in reversed list)
    final chatProvider = context.read<ChatProvider>();
    final messages = chatProvider.messages;
    final aiIndex = messages.indexOf(aiMessage);

    String? userQuestion;
    // In reversed list, user message comes after AI message (higher index)
    if (aiIndex >= 0 && aiIndex < messages.length - 1) {
      final nextMessage = messages[aiIndex + 1];
      if (nextMessage.isUser) {
        userQuestion = nextMessage.content;
      }
    }

    // Build share text with Q&A format and branding
    final StringBuffer shareText = StringBuffer();

    shareText.writeln('═══════════════════════');
    shareText.writeln('🙏 KRISHNA AI');
    shareText.writeln('Divine Wisdom for Modern Life');
    shareText.writeln('═══════════════════════');
    shareText.writeln();

    if (userQuestion != null) {
      shareText.writeln('❓ Question:');
      shareText.writeln(userQuestion);
      shareText.writeln();
    }

    shareText.writeln('🙏 Krishna says:');
    shareText.writeln(aiMessage.content);
    shareText.writeln();
    shareText.writeln('───────────────────────');
    shareText.writeln('Download Krishna AI App');
    shareText.writeln('Your Divine Guide 🙏');

    Share.share(shareText.toString());
  }

  void _startNewConversation() {
    final chatProvider = context.read<ChatProvider>();
    if (chatProvider.hasMessages) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.grey900,
          title: const Text(
            'Start New Conversation',
            style: TextStyle(color: AppColors.white, fontFamily: 'Satoshi'),
          ),
          content: const Text(
            'Your current conversation will be saved. Start a fresh conversation with Krishna?',
            style: TextStyle(color: AppColors.grey300, fontFamily: 'Satoshi'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: AppColors.grey400)),
            ),
            TextButton(
              onPressed: () {
                context.read<ChatProvider>().startNewConversation();
                Navigator.pop(context);
              },
              child: const Text(
                'Start New',
                style: TextStyle(color: AppColors.softGold),
              ),
            ),
          ],
        ),
      );
    } else {
      // No messages, just show a snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Already in a fresh conversation',
            style: TextStyle(fontFamily: 'Satoshi'),
          ),
          backgroundColor: AppColors.krishnaGreen.withValues(alpha: 0.9),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  void dispose() {
    // Save conversation when leaving the screen
    final chatProvider = context.read<ChatProvider>();
    if (chatProvider.hasMessages) {
      chatProvider.saveCurrentConversation();
    }
    _messageController.dispose();
    _scrollController.dispose();
    _waveController.dispose();
    _breatheController.dispose();
    _typingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > AppDimensions.breakpointTablet;
    final chatProvider = context.watch<ChatProvider>();

    // Auto-scroll when streaming
    if (chatProvider.isStreaming) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }

    return Scaffold(
      key: _scaffoldKey,
      extendBodyBehindAppBar: true,
      endDrawer: _buildConversationDrawer(chatProvider),
      appBar: _buildGlassAppBar(chatProvider),
      body: Container(
        height: size.height,
        decoration: const BoxDecoration(gradient: AppColors.zenGradient),
        child: Stack(
          children: [
            // Animated feather background with blur
            _buildBlurredFeatherBackground(size),

            // Abstract Background Elements
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.indigo.withValues(alpha: 0.2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.indigo.withValues(alpha: 0.2),
                      blurRadius: 100,
                      spreadRadius: 50,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 100,
              left: -50,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.deepPurple.withValues(alpha: 0.15),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.deepPurple.withValues(alpha: 0.15),
                      blurRadius: 80,
                      spreadRadius: 40,
                    ),
                  ],
                ),
              ),
            ),

            // Main Content
            SafeArea(
              child: Column(
                children: [
                  Expanded(child: _buildMessagesList(isDesktop, chatProvider)),
                  if (chatProvider.isLoading) _buildLoadingIndicator(),
                  if (chatProvider.error.isNotEmpty)
                    _buildErrorMessage(chatProvider),
                  _buildInputArea(isDesktop, chatProvider),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildGlassAppBar(ChatProvider chatProvider) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.midnightBlue.withValues(alpha: 0.7),
          border: Border(
            bottom: BorderSide(color: AppColors.white.withValues(alpha: 0.05)),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: AppColors.white,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.white.withValues(alpha: 0.1),
                              ),
                              image: const DecorationImage(
                                image: AssetImage('assets/images/logo.png'),
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Krishna AI',
                                style: TextStyle(
                                  fontFamily: 'Satoshi',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              if (chatProvider.isStreaming)
                                Text(
                                  'typing...',
                                  style: TextStyle(
                                    fontFamily: 'Satoshi',
                                    fontSize: 11,
                                    color: AppColors.softGold.withValues(alpha: 0.8),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    _buildAppBarAction(
                      icon: Icons.add_rounded,
                      tooltip: 'New Chat',
                      onTap: () => _startNewConversation(),
                    ),
                    const SizedBox(width: 8),
                    _buildAppBarAction(
                      icon: Icons.history_rounded,
                      tooltip: 'Chat History',
                      onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
                    ),
                    const SizedBox(width: 8),
                    _buildAppBarAction(
                      icon: Icons.favorite_border_rounded,
                      tooltip: 'Support Us',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const ContributionScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBarAction({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 22),
      color: AppColors.white.withValues(alpha: 0.8),
      tooltip: tooltip,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.white.withValues(alpha: 0.05),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildMessagesList(bool isDesktop, ChatProvider chatProvider) {
    if (!chatProvider.hasMessages && !chatProvider.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                size: 40,
                color: AppColors.white.withValues(alpha: 0.3),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Start your conversation...',
              style: TextStyle(
                fontFamily: 'Satoshi',
                fontSize: 16,
                color: AppColors.white.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: isDesktop
          ? MediaQuery.of(context).size.width * 0.6
          : double.infinity,
      alignment: Alignment.topCenter,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        itemCount: chatProvider.messages.length,
        reverse: true,
        itemBuilder: (context, index) {
          final message = chatProvider.messages[index];
          final isStreaming = chatProvider.isStreaming &&
              message.id == chatProvider.streamingMessageId;
          return _buildMessageBubble(message, isStreaming: isStreaming);
        },
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, {bool isStreaming = false}) {
    final isUser = message.isUser;
    return Padding(
      padding: EdgeInsets.only(
        left: isUser ? 50 : 0,
        right: isUser ? 0 : 50,
        bottom: 20,
      ),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              gradient: isUser ? AppColors.primaryGradient : null,
              color: isUser ? null : AppColors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(24),
                topRight: const Radius.circular(24),
                bottomLeft: Radius.circular(isUser ? 24 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 24),
              ),
              border: isUser
                  ? null
                  : Border.all(color: AppColors.white.withValues(alpha: 0.05)),
              boxShadow: [
                if (isUser)
                  BoxShadow(
                    color: AppColors.krishnaGreen.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.content.isEmpty && isStreaming
                      ? ''
                      : message.content,
                  style: TextStyle(
                    fontFamily: 'Satoshi',
                    fontSize: 16,
                    height: 1.5,
                    color: isUser ? AppColors.white : AppColors.grey200,
                  ),
                ),
                // Streaming cursor
                if (isStreaming)
                  AnimatedBuilder(
                    animation: _typingAnimation,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _typingAnimation.value < 0.5 ? 1 : 0,
                        child: Container(
                          width: 8,
                          height: 20,
                          margin: const EdgeInsets.only(top: 2),
                          decoration: BoxDecoration(
                            color: AppColors.softGold,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          if (!isUser && message.content.isNotEmpty && !isStreaming) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildActionIcon(
                  Icons.copy_rounded,
                  () => _copyToClipboard(message.content),
                ),
                const SizedBox(width: 12),
                _buildActionIcon(Icons.share_rounded, () {
                  _shareMessage(message);
                }),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionIcon(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(
          icon,
          size: 16,
          color: AppColors.white.withValues(alpha: 0.3),
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, bottom: 20),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.white.withValues(alpha: 0.05)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated typing dots
              AnimatedBuilder(
                animation: _typingAnimation,
                builder: (context, child) {
                  return Row(
                    children: List.generate(3, (index) {
                      final delay = index * 0.2;
                      final animValue =
                          ((_typingAnimation.value + delay) % 1.0);
                      final scale = 0.5 + (math.sin(animValue * math.pi) * 0.5);
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        child: Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.softGold,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      );
                    }),
                  );
                },
              ),
              const SizedBox(width: 12),
              Text(
                'Krishna is thinking...',
                style: TextStyle(
                  fontFamily: 'Satoshi',
                  fontSize: 14,
                  color: AppColors.white.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorMessage(ChatProvider chatProvider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.error,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              chatProvider.error,
              style: const TextStyle(
                color: AppColors.error,
                fontFamily: 'Satoshi',
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: AppColors.error),
            onPressed: () => chatProvider.clearError(),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(bool isDesktop, ChatProvider chatProvider) {
    final isProcessing = chatProvider.isLoading || chatProvider.isStreaming;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.midnightBlue.withValues(alpha: 0.0),
            AppColors.midnightBlue.withValues(alpha: 0.8),
          ],
        ),
      ),
      child: Center(
        child: SizedBox(
          width: isDesktop
              ? MediaQuery.of(context).size.width * 0.6
              : double.infinity,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  maxLines: 5,
                  minLines: 1,
                  enabled: !isProcessing,
                  onSubmitted: (_) => _sendMessage(),
                  onChanged: (value) {
                    setState(() {
                      _currentInput = value;
                    });
                  },
                  style: const TextStyle(
                    fontFamily: 'Satoshi',
                    fontSize: 16,
                    color: AppColors.softCream,
                    fontWeight: FontWeight.w500,
                  ),
                  cursorColor: AppColors.sacredOrange,
                  decoration: InputDecoration(
                    hintText: isProcessing
                        ? 'Please wait...'
                        : 'Ask Krishna anything...',
                    hintStyle: TextStyle(
                      fontFamily: 'Satoshi',
                      color: AppColors.grey400,
                      fontWeight: FontWeight.w400,
                    ),
                    filled: true,
                    fillColor: AppColors.black.withValues(alpha: 0.2),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50),
                      borderSide: BorderSide(
                        color: AppColors.krishnaGreen.withValues(alpha: 0.5),
                        width: 1.5,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50),
                      borderSide: BorderSide(
                        color: AppColors.krishnaGreen.withValues(alpha: 0.5),
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50),
                      borderSide: const BorderSide(
                        color: AppColors.krishnaGreen,
                        width: 2,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(50),
                      borderSide: BorderSide(
                        color: AppColors.grey600.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Microphone button
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    gradient: _isListening ? AppColors.orangeGradient : null,
                    color: !_isListening
                        ? AppColors.white.withValues(alpha: 0.1)
                        : null,
                    shape: BoxShape.circle,
                    boxShadow: _isListening
                        ? [
                            BoxShadow(
                              color: AppColors.sacredOrange.withValues(alpha: 0.4),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                  child: IconButton(
                    onPressed: isProcessing ? null : _toggleListening,
                    icon: Icon(
                      _isListening ? Icons.mic : Icons.mic_none_rounded,
                      size: 24,
                      color: _isListening
                          ? AppColors.white
                          : AppColors.white.withValues(alpha: 0.5),
                    ),
                    tooltip: _isListening ? 'Stop recording' : 'Voice input',
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // Send button
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    gradient: _currentInput.isNotEmpty && !isProcessing
                        ? AppColors.orangeGradient
                        : null,
                    color: _currentInput.isEmpty || isProcessing
                        ? AppColors.white.withValues(alpha: 0.1)
                        : null,
                    shape: BoxShape.circle,
                    boxShadow: _currentInput.isNotEmpty && !isProcessing
                        ? [
                            BoxShadow(
                              color: AppColors.sacredOrange.withValues(
                                alpha: 0.4,
                              ),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                  child: IconButton(
                    onPressed: isProcessing ? null : _sendMessage,
                    icon: Icon(
                      Icons.arrow_upward_rounded,
                      size: 24,
                      color: _currentInput.isNotEmpty && !isProcessing
                          ? AppColors.white
                          : AppColors.white.withValues(alpha: 0.3),
                    ),
                    tooltip: 'Send',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConversationDrawer(ChatProvider chatProvider) {
    return Drawer(
      backgroundColor: AppColors.midnightBlue,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.white.withValues(alpha: 0.1),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.softGold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.history_rounded,
                      color: AppColors.softGold,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Past Conversations',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                        Text(
                          'Your spiritual journey',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 12,
                            color: AppColors.grey400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: AppColors.grey400),
                  ),
                ],
              ),
            ),

            // New Chat Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: InkWell(
                onTap: () {
                  Navigator.pop(context);
                  _startNewConversation();
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.krishnaGreen.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_rounded, color: AppColors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'New Conversation',
                        style: TextStyle(
                          fontFamily: 'Satoshi',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Conversations List
            Expanded(
              child: chatProvider.conversations.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 48,
                            color: AppColors.grey600,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No past conversations',
                            style: TextStyle(
                              fontFamily: 'Satoshi',
                              fontSize: 14,
                              color: AppColors.grey500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Start seeking wisdom from Krishna',
                            style: TextStyle(
                              fontFamily: 'Satoshi',
                              fontSize: 12,
                              color: AppColors.grey600,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: chatProvider.conversations.length,
                      itemBuilder: (context, index) {
                        final conversation = chatProvider.conversations[index];
                        final isCurrentConversation =
                            conversation.id == chatProvider.currentConversation?.id;
                        return _buildConversationTile(
                          conversation,
                          isCurrentConversation,
                          chatProvider,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConversationTile(
    Conversation conversation,
    bool isCurrentConversation,
    ChatProvider chatProvider,
  ) {
    final timeAgo = _getTimeAgo(conversation.updatedAt);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: Key(conversation.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
        ),
        confirmDismiss: (direction) async {
          return await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: AppColors.grey900,
              title: const Text(
                'Delete Conversation',
                style: TextStyle(color: AppColors.white, fontFamily: 'Satoshi'),
              ),
              content: const Text(
                'This conversation will be permanently deleted.',
                style: TextStyle(color: AppColors.grey300, fontFamily: 'Satoshi'),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel', style: TextStyle(color: AppColors.grey400)),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Delete', style: TextStyle(color: AppColors.error)),
                ),
              ],
            ),
          );
        },
        onDismissed: (direction) {
          chatProvider.deleteConversation(conversation.id);
        },
        child: InkWell(
          onTap: () {
            chatProvider.switchToConversation(conversation.id);
            Navigator.pop(context);
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isCurrentConversation
                  ? AppColors.softGold.withValues(alpha: 0.1)
                  : AppColors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCurrentConversation
                    ? AppColors.softGold.withValues(alpha: 0.3)
                    : AppColors.white.withValues(alpha: 0.05),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        conversation.title,
                        style: TextStyle(
                          fontFamily: 'Satoshi',
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: isCurrentConversation
                              ? AppColors.softGold
                              : AppColors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isCurrentConversation)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.softGold.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Active',
                          style: TextStyle(
                            fontFamily: 'Satoshi',
                            fontSize: 10,
                            color: AppColors.softGold,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 12,
                      color: AppColors.grey500,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      timeAgo,
                      style: TextStyle(
                        fontFamily: 'Satoshi',
                        fontSize: 11,
                        color: AppColors.grey500,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${conversation.messageCount} messages',
                      style: TextStyle(
                        fontFamily: 'Satoshi',
                        fontSize: 11,
                        color: AppColors.grey500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }

  Widget _buildBlurredFeatherBackground(Size size) {
    return AnimatedBuilder(
      animation: Listenable.merge([_waveAnimation, _breatheAnimation]),
      builder: (context, child) {
        final subtleRotation = math.sin(_waveAnimation.value * 0.5) * 0.03;

        final featherSize = size.width * 1.8;
        final centerX = (size.width - featherSize) / 2;
        final topPosition = size.height - (featherSize * 0.7);

        return SizedBox(
          width: size.width,
          height: size.height,
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: centerX,
                    top: topPosition,
                    child: Transform.rotate(
                      angle: subtleRotation,
                      alignment: const Alignment(0, 0.4),
                      child: Transform.scale(
                        scale: 0.98 + (_breatheAnimation.value * 0.04),
                        alignment: const Alignment(0, 0.4),
                        child: Opacity(
                          opacity: 0.18,
                          child: Image.asset(
                            AppAssets.feather,
                            width: featherSize,
                            height: featherSize,
                            fit: BoxFit.contain,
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
      },
    );
  }
}
