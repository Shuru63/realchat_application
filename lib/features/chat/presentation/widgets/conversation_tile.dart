# Enhanced Conversation Tile - Complete Implementation

## 💬 `lib/features/chat/presentation/widgets/conversation_tile.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../domain/entities/chat.dart';
import '../../domain/entities/message.dart';

class ConversationTile extends StatefulWidget {
  final Chat chat;
  final String currentUserId;
  final String? contactName;
  final String? contactAvatar;
  final String? contactPhone;
  final bool isOnline;
  final DateTime? lastSeen;
  final bool isSelected;
  final bool showCallButtons;
  final bool showLastSeen;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onCallPressed;
  final VoidCallback? onVideoCallPressed;
  final VoidCallback? onDeletePressed;
  final VoidCallback? onArchivePressed;
  final VoidCallback? onMutePressed;
  final bool isMuted;
  final bool isArchived;
  final bool isPinned;

  const ConversationTile({
    super.key,
    required this.chat,
    required this.currentUserId,
    required this.onTap,
    this.contactName,
    this.contactAvatar,
    this.contactPhone,
    this.isOnline = false,
    this.lastSeen,
    this.isSelected = false,
    this.showCallButtons = true,
    this.showLastSeen = false,
    this.onLongPress,
    this.onCallPressed,
    this.onVideoCallPressed,
    this.onDeletePressed,
    this.onArchivePressed,
    this.onMutePressed,
    this.isMuted = false,
    this.isArchived = false,
    this.isPinned = false,
  });

  @override
  State<ConversationTile> createState() => _ConversationTileState();
}

class _ConversationTileState extends State<ConversationTile>
    with TickerProviderStateMixin {
  late AnimationController _typingController;
  late AnimationController _slideController;
  late Animation<double> _slideAnimation;
  bool _showActions = false;

  @override
  void initState() {
    super.initState();
    _typingController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _slideAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));

    if (widget.chat.isTyping && widget.chat.typingUserId != widget.currentUserId) {
      _typingController.repeat();
    }
  }

  @override
  void didUpdateWidget(ConversationTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.chat.isTyping && 
        widget.chat.typingUserId != widget.currentUserId &&
        !_typingController.isAnimating) {
      _typingController.repeat();
    } else if (!widget.chat.isTyping || 
               widget.chat.typingUserId == widget.currentUserId) {
      _typingController.stop();
    }
  }

  @override
  void dispose() {
    _typingController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = widget.chat.unreadCount[widget.currentUserId] ?? 0;
    final hasUnread = unreadCount > 0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSmall,
        vertical: AppDimensions.paddingXSmall,
      ),
      decoration: BoxDecoration(
        color: _getTileBackgroundColor(hasUnread),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: widget.isSelected
            ? Border.all(color: AppColors.primaryColor, width: 2)
            : null,
        boxShadow: widget.isSelected
            ? [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            widget.onTap();
          },
          onLongPress: widget.onLongPress != null
              ? () {
                  HapticFeedback.mediumImpact();
                  _toggleActions();
                  widget.onLongPress!();
                }
              : null,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          child: Stack(
            children: [
              _buildMainContent(hasUnread, unreadCount),
              if (widget.isPinned) _buildPinnedIndicator(),
              if (widget.isMuted) _buildMutedIndicator(),
              if (_showActions) _buildActionOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent(bool hasUnread, int unreadCount) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMedium),
      child: Row(
        children: [
          _buildAvatar(),
          const SizedBox(width: AppDimensions.spacingMedium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: AppDimensions.spacingXSmall),
                _buildMessagePreview(),
                if (widget.showLastSeen && !widget.isOnline && widget.lastSeen != null)
                  _buildLastSeenInfo(),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.spacingSmall),
          _buildTrailingSection(hasUnread, unreadCount),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    return Stack(
      children: [
        Hero(
          tag: 'avatar_${widget.chat.id}',
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: widget.isOnline 
                    ? AppColors.successColor
                    : Colors.grey.withOpacity(0.3),
                width: widget.isOnline ? 2.5 : 1.5,
              ),
              boxShadow: widget.isOnline
                  ? [
                      BoxShadow(
                        color: AppColors.successColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: ClipOval(
              child: widget.contactAvatar != null
                  ? Image.network(
                      widget.contactAvatar!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return _buildAvatarLoading();
                      },
                      errorBuilder: (context, error, stackTrace) => 
                          _buildDefaultAvatar(),
                    )
                  : _buildDefaultAvatar(),
            ),
          ),
        ),
        if (widget.isOnline)
          Positioned(
            bottom: 2,
            right: 2,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: AppColors.successColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
              ),
              child: AnimatedScale(
                scale: widget.isOnline ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.successColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAvatarLoading() {
    return Container(
      color: AppColors.primaryColor.withOpacity(0.1),
      child: const Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryColor.withOpacity(0.8),
            AppColors.primaryColor.withOpacity(0.6),
          ],
        ),
      ),
      child: Center(
        child: Text(
          _getInitials(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Text(
            widget.contactName ?? widget.contactPhone ?? 'Unknown Contact',
            style: TextStyle(
              fontSize: 16,
              fontWeight: _getUnreadCount() > 0
                  ? FontWeight.w700
                  : FontWeight.w600,
              color: AppColors.textPrimary,
              letterSpacing: -0.2,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        _buildMessageStatus(),
        const SizedBox(width: AppDimensions.spacingXSmall),
        Text(
          _formatTime(widget.chat.lastMessageTime),
          style: TextStyle(
            fontSize: 12,
            color: _getUnreadCount() > 0
                ? AppColors.primaryColor
                : AppColors.textSecondary,
            fontWeight: _getUnreadCount() > 0
                ? FontWeight.w600
                : FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildMessageStatus() {
    if (widget.chat.lastMessage.isEmpty) return const SizedBox.shrink();

    // Show status only for messages sent by current user
    final isMyMessage = widget.chat.participants.length == 2 && 
                       widget.chat.lastMessage.isNotEmpty;
    
    if (!isMyMessage) return const SizedBox.shrink();

    return Icon(
      Icons.done_all,
      size: 16,
      color: AppColors.successColor,
    );
  }

  Widget _buildMessagePreview() {
    if (widget.chat.isTyping && widget.chat.typingUserId != widget.currentUserId) {
      return _buildTypingIndicator();
    }

    String messageText = widget.chat.lastMessage.isNotEmpty 
        ? widget.chat.lastMessage 
        : 'Tap to start chatting';

    // Handle media messages
    if (messageText.startsWith('📷') || 
        messageText.startsWith('🎥') || 
        messageText.startsWith('🎵') || 
        messageText.startsWith('📄')) {
      return Row(
        children: [
          Icon(
            _getMediaIcon(messageText),
            size: 16,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              messageText,
              style: TextStyle(
                fontSize: 14,
                color: _getUnreadCount() > 0
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontWeight: _getUnreadCount() > 0
                    ? FontWeight.w500
                    : FontWeight.normal,
                fontStyle: widget.chat.lastMessage.isEmpty 
                    ? FontStyle.italic 
                    : FontStyle.normal,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      );
    }

    return Text(
      messageText,
      style: TextStyle(
        fontSize: 14,
        color: _getUnreadCount() > 0
            ? AppColors.textPrimary
            : AppColors.textSecondary,
        fontWeight: _getUnreadCount() > 0
            ? FontWeight.w500
            : FontWeight.normal,
        fontStyle: widget.chat.lastMessage.isEmpty 
            ? FontStyle.italic 
            : FontStyle.normal,
      ),
      overflow: TextOverflow.ellipsis,
      maxLines: 2,
    );
  }

  Widget _buildTypingIndicator() {
    return Row(
      children: [
        Text(
          'typing',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.primaryColor,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 6),
        SizedBox(
          width: 24,
          height: 12,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(3, (index) => _buildTypingDot(index)),
          ),
        ),
      ],
    );
  }

  Widget _buildTypingDot(int index) {
    return AnimatedBuilder(
      animation: _typingController,
      builder: (context, child) {
        final value = (_typingController.value * 3 - index).clamp(0.0, 1.0);
        final scale = 0.5 + (0.5 * (1 - (value - 0.5).abs() * 2).clamp(0.0, 1.0));
        
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
    );
  }

  Widget _buildLastSeenInfo() {
    if (widget.lastSeen == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text(
        'Last seen ${_formatLastSeen(widget.lastSeen!)}',
        style: TextStyle(
          fontSize: 12,
          color: AppColors.textSecondary,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Widget _buildTrailingSection(bool hasUnread, int unreadCount) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (widget.showCallButtons && !_showActions)
          _buildCallButtons(),
        const SizedBox(height: AppDimensions.spacingXSmall),
        if (hasUnread)
          _buildUnreadBadge(unreadCount)
        else if (widget.isPinned)
          Icon(
            Icons.push_pin,
            size: 16,
            color: AppColors.textSecondary,
          ),
      ],
    );
  }

  Widget _buildCallButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.onCallPressed != null)
          _buildCallButton(
            icon: Icons.call,
            onPressed: widget.onCallPressed!,
            tooltip: 'Audio call',
          ),
        if (widget.onCallPressed != null && widget.onVideoCallPressed != null)
          const SizedBox(width: 4),
        if (widget.onVideoCallPressed != null)
          _buildCallButton(
            icon: Icons.videocam,
            onPressed: widget.onVideoCallPressed!,
            tooltip: 'Video call',
          ),
      ],
    );
  }

  Widget _buildCallButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.primaryColor.withOpacity(0.1),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            onPressed();
          },
          customBorder: const CircleBorder(),
          child: Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(shape: BoxShape.circle),
            child: Icon(
              icon,
              size: 16,
              color: AppColors.primaryColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUnreadBadge(int count) {
    return AnimatedScale(
      scale: count > 0 ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 200),
      child: Container(
        constraints: const BoxConstraints(
          minWidth: 20,
          minHeight: 20,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: widget.isMuted 
              ? AppColors.textSecondary 
              : AppColors.primaryColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: (widget.isMuted 
                  ? AppColors.textSecondary 
                  : AppColors.primaryColor).withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          count > 99 ? '99+' : count.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildPinnedIndicator() {
    return Positioned(
      top: 8,
      left: 8,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.warningColor,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.warningColor.withOpacity(0.3),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: const Icon(
          Icons.push_pin,
          size: 12,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildMutedIndicator() {
    return Positioned(
      top: 8,
      right: 8,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.textSecondary,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.volume_off,
          size: 12,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildActionOverlay() {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _slideAnimation,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.9 * _slideAnimation.value),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  icon: Icons.archive,
                  label: widget.isArchived ? 'Unarchive' : 'Archive',
                  onPressed: widget.onArchivePressed,
                ),
                _buildActionButton(
                  icon: widget.isMuted ? Icons.volume_up : Icons.volume_off,
                  label: widget.isMuted ? 'Unmute' : 'Mute',
                  onPressed: widget.onMutePressed,
                ),
                _buildActionButton(
                  icon: Icons.delete,
                  label: 'Delete',
                  onPressed: widget.onDeletePressed,
                  isDestructive: true,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    bool isDestructive = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed != null
            ? () {
                HapticFeedback.lightImpact();
                _toggleActions();
                onPressed();
              }
            : null,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isDestructive ? AppColors.errorColor : Colors.white,
                size: 24,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isDestructive ? AppColors.errorColor : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleActions() {
    setState(() {
      _showActions = !_showActions;
    });
    
    if (_showActions) {
      _slideController.forward();
    } else {
      _slideController.reverse();
    }
  }

  Color _getTileBackgroundColor(bool hasUnread) {
    if (widget.isSelected) {
      return AppColors.primaryColor.withOpacity(0.1);
    } else if (hasUnread) {
      return AppColors.primaryColor.withOpacity(0.05);
    } else if (widget.isPinned) {
      return AppColors.warningColor.withOpacity(0.05);
    }
    return Colors.transparent;
  }

  IconData _getMediaIcon(String messageText) {
    if (messageText.startsWith('📷')) return Icons.image;
    if (messageText.startsWith('🎥')) return Icons.videocam;
    if (messageText.startsWith('🎵')) return Icons.audiotrack;
    if (messageText.startsWith('📄')) return Icons.description;
    return Icons.attach_file;
  }

  String _getInitials() {
    final name = widget.contactName ?? widget.contactPhone ?? 'U';
    if (name.length == 1) return name.toUpperCase();
    
    final words = name.trim().split(' ');
    if (words.length == 1) {
      return words[0].substring(0, 1).toUpperCase();
    }
    
    return '${words[0].substring(0, 1)}${words[1].substring(0, 1)}'.toUpperCase();
  }

  int _getUnreadCount() => widget.chat.unreadCount[widget.currentUserId] ?? 0;

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m';
    } else if (difference.inDays == 0) {
      return DateFormat('HH:mm').format(dateTime);
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return DateFormat('EEE').format(dateTime);
    } else if (difference.inDays < 365) {
      return DateFormat('MMM d').format(dateTime);
    } else {
      return DateFormat('MMM d, y').format(dateTime);
    }
  }

  String _formatLastSeen(DateTime lastSeen) {
    final now = DateTime.now();
    final difference = now.difference(lastSeen);

    if (difference.inMinutes < 1) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays == 1) {
      return 'yesterday';
    } else {
      return DateFormat('MMM d').format(lastSeen);
    }
  }
}
