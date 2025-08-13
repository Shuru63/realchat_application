// lib/features/call/presentation/pages/call_history_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../domain/entities/call_entity.dart';
import '../providers/call_history_provider.dart';
import '../widgets/call_history_item.dart';
import '../widgets/empty_call_history.dart';

class CallHistoryPage extends ConsumerStatefulWidget {
  const CallHistoryPage({super.key});

  @override
  ConsumerState<CallHistoryPage> createState() => _CallHistoryPageState();
}

class _CallHistoryPageState extends ConsumerState<CallHistoryPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(callHistoryProvider.notifier).loadCallHistory();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final callHistoryState = ref.watch(callHistoryProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: _buildAppBar(context),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: callHistoryState.when(
          data: (callHistory) => _buildCallHistoryList(callHistory),
          loading: () => const Center(child: LoadingWidget()),
          error: (error, stackTrace) => CustomErrorWidget(
            message: error.toString(),
            onRetry: () => ref.read(callHistoryProvider.notifier).loadCallHistory(),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.primaryColor,
      foregroundColor: AppColors.whiteColor,
      elevation: 0,
      title: const Text(
        AppStrings.callHistory,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: AppDimensions.fontSizeLarge,
        ),
      ),
      actions: [
        IconButton(
          onPressed: _showCallHistoryOptions,
          icon: const Icon(Icons.more_vert),
        ),
      ],
    );
  }

  Widget _buildCallHistoryList(List<CallEntity> callHistory) {
    if (callHistory.isEmpty) {
      return const EmptyCallHistory();
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(
        vertical: AppDimensions.paddingSmall,
      ),
      itemCount: callHistory.length,
      itemBuilder: (context, index) {
        final call = callHistory[index];
        return CallHistoryItem(
          call: call,
          onTap: () => _onCallHistoryItemTap(call),
          onCallBack: () => _onCallBack(call),
          onDelete: () => _onDeleteCallHistory(call),
        );
      },
    );
  }

  Future<void> _onRefresh() async {
    await ref.read(callHistoryProvider.notifier).refreshCallHistory();
  }

  void _onCallHistoryItemTap(CallEntity call) {
    _showCallHistoryDetails(call);
  }

  void _onCallBack(CallEntity call) {
    _initiateCall(call.contactId, call.callType);
  }

  void _onDeleteCallHistory(CallEntity call) {
    _showDeleteConfirmation(call);
  }

  void _initiateCall(String contactId, CallType callType) {
    final callId = DateTime.now().millisecondsSinceEpoch.toString();
    
    context.push(
      '/call',
      extra: {
        'callId': callId,
        'userId': contactId,
        'callType': callType,
        'isOutgoing': true,
      },
    );
  }

  void _showCallHistoryDetails(CallEntity call) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusMedium),
        ),
      ),
      builder: (context) => _buildCallDetailsBottomSheet(call),
    );
  }

  Widget _buildCallDetailsBottomSheet(CallEntity call) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLarge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.greyColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spacingLarge),
          Text(
            AppStrings.callDetails,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: AppDimensions.spacingMedium),
          _buildDetailRow(
            AppStrings.contact,
            call.contactName ?? 'Unknown',
          ),
          _buildDetailRow(
            AppStrings.callType,
            call.callType == CallType.audio 
                ? AppStrings.voiceCall 
                : AppStrings.videoCall,
          ),
          _buildDetailRow(
            AppStrings.duration,
            _formatDuration(call.duration),
          ),
          _buildDetailRow(
            AppStrings.status,
            _getCallStatusText(call.status),
          ),
          _buildDetailRow(
            AppStrings.time,
            _formatCallTime(call.timestamp),
          ),
          const SizedBox(height: AppDimensions.spacingLarge),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _onCallBack(call);
                  },
                  icon: Icon(
                    call.callType == CallType.audio 
                        ? Icons.call 
                        : Icons.video_call,
                    color: AppColors.primaryColor,
                  ),
                  label: Text(
                    AppStrings.callBack,
                    style: TextStyle(color: AppColors.primaryColor),
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingMedium),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _onDeleteCallHistory(call);
                  },
                  icon: const Icon(Icons.delete, color: Colors.white),
                  label: const Text(
                    AppStrings.delete,
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spacingSmall),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.greyColor,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  void _showCallHistoryOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusMedium),
        ),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text(AppStrings.refresh),
              onTap: () {
                Navigator.of(context).pop();
                ref.read(callHistoryProvider.notifier).refreshCallHistory();
              },
            ),
            ListTile(
              leading: const Icon(Icons.clear_all, color: Colors.red),
              title: const Text(
                AppStrings.clearAllHistory,
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.of(context).pop();
                _showClearAllConfirmation();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(CallEntity call) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.deleteCallHistory),
        content: const Text(AppStrings.deleteCallHistoryConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(callHistoryProvider.notifier).deleteCallHistory(call.id);
            },
            child: const Text(
              AppStrings.delete,
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearAllConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.clearAllHistory),
        content: const Text(AppStrings.clearAllHistoryConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(callHistoryProvider.notifier).clearAllHistory();
            },
            child: const Text(
              AppStrings.clear,
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration? duration) {
    if (duration == null) return AppStrings.unknown;
    
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    
    if (minutes > 0) {
      return '$minutes:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '0:${seconds.toString().padLeft(2, '0')}';
    }
  }

  String _getCallStatusText(CallStatus status) {
    switch (status) {
      case CallStatus.completed:
        return AppStrings.completed;
      case CallStatus.missed:
        return AppStrings.missed;
      case CallStatus.cancelled:
        return AppStrings.cancelled;
      case CallStatus.declined:
        return AppStrings.declined;
      case CallStatus.failed:
        return AppStrings.failed;
      default:
        return AppStrings.unknown;
    }
  }

  String _formatCallTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      return 'Today ${_formatTime(timestamp)}';
    } else if (difference.inDays == 1) {
      return 'Yesterday ${_formatTime(timestamp)}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }

  String _formatTime(DateTime timestamp) {
    final hour = timestamp.hour;
    final minute = timestamp.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    
    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }
}