import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconex_flutter/iconex_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../models/chat_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/status_badge.dart';
import 'lead_chat_screen.dart';

class WhatsappChatsScreen extends StatefulWidget {
  final bool initialUnreadOnly;
  const WhatsappChatsScreen({super.key, this.initialUnreadOnly = false});

  @override
  State<WhatsappChatsScreen> createState() => _WhatsappChatsScreenState();
}

class _WhatsappChatsScreenState extends State<WhatsappChatsScreen> with WidgetsBindingObserver {
  final _searchController = TextEditingController();
  Timer? _debounceTimer;
  Timer? _autoRefreshTimer;
  late bool _unreadOnly;

  @override
  void initState() {
    super.initState();
    _unreadOnly = widget.initialUnreadOnly;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshInbox();
      _startAutoRefresh();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _debounceTimer?.cancel();
    _autoRefreshTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshInbox();
      _startAutoRefresh();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _autoRefreshTimer?.cancel();
    }
  }

  void _startAutoRefresh() {
    _autoRefreshTimer?.cancel();
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted && !context.read<ChatProvider>().isLoadingInbox) {
        _refreshInbox();
      }
    });
  }

  Future<void> _refreshInbox() async {
    if (!mounted) return;
    await context.read<ChatProvider>().fetchChatsInbox(
          search: _searchController.text.trim(),
          unreadOnly: _unreadOnly,
        );
  }

  void _onSearchChanged(String val) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      _refreshInbox();
    });
    setState(() {});
  }

  void _onToggleFilter(bool unreadOnly) {
    if (_unreadOnly == unreadOnly) return;
    setState(() => _unreadOnly = unreadOnly);
    _refreshInbox();
  }

  Future<void> _openChat(ChatInboxItemModel item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LeadChatScreen(
          leadId: item.leadId,
          leadName: item.leadName,
          phone: item.phone,
        ),
      ),
    );
    if (mounted) {
      _refreshInbox();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final chatProv = context.watch<ChatProvider>();
    final inbox = chatProv.inboxData;
    final chats = inbox?.chats ?? [];
    final unreadMsgs = chatProv.totalUnreadMessages;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(24),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withAlpha(36)),
              ),
              child: const Icon(
                Icons.chat_rounded,
                color: Color(0xFF6EE7B7),
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WhatsApp Chats',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  if (unreadMsgs > 0)
                    Text(
                      '$unreadMsgs unread message${unreadMsgs == 1 ? '' : 's'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF6EE7B7),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Iconex.light.loading, color: Colors.white, size: 20),
            tooltip: 'Refresh Chats',
            onPressed: _refreshInbox,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Search + All/Unread Filter Header
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border, width: 1),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    onSubmitted: (_) => _refreshInbox(),
                    style: GoogleFonts.plusJakartaSans(fontSize: 13.5, fontWeight: FontWeight.w500),
                    decoration: InputDecoration(
                      filled: false,
                      hintText: 'Search WhatsApp chats by name, phone...',
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: AppColors.textTertiary,
                      ),
                      prefixIcon: Icon(Iconex.light.search, size: 19, color: AppColors.textSecondary),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                _onSearchChanged('');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceSecondary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _onToggleFilter(false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                            decoration: BoxDecoration(
                              color: !_unreadOnly ? Colors.white : Colors.transparent,
                              borderRadius: BorderRadius.circular(9),
                              border: !_unreadOnly
                                  ? Border.all(color: AppColors.border, width: 0.8)
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                'All Chats',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: !_unreadOnly ? FontWeight.w700 : FontWeight.w600,
                                  color: !_unreadOnly
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _onToggleFilter(true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                            decoration: BoxDecoration(
                              color: _unreadOnly ? AppColors.whatsappDark : Colors.transparent,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.mark_chat_unread_rounded,
                                    size: 14,
                                    color: _unreadOnly ? Colors.white : AppColors.whatsappDark,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      unreadMsgs > 0 ? 'Unread ($unreadMsgs)' : 'Unread',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: _unreadOnly ? Colors.white : AppColors.whatsappDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          if (chatProv.inboxError != null && chats.isNotEmpty)
            NetworkErrorBanner(
              message: chatProv.inboxError!,
              isNetworkError: chatProv.isInboxNetworkError,
              onRetry: _refreshInbox,
            ),

          Expanded(
            child: chatProv.isLoadingInbox && inbox == null
                ? const ShimmerLeadList(count: 6)
                : RefreshIndicator(
                    onRefresh: _refreshInbox,
                    color: AppColors.whatsappDark,
                    child: chatProv.inboxError != null && chats.isEmpty
                        ? EmptyState.apiError(
                            message: chatProv.inboxError!,
                            isNetworkError: chatProv.isInboxNetworkError,
                            onRetry: _refreshInbox,
                          )
                        : chats.isEmpty
                            ? _buildEmptyState()
                            : ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                                itemCount: chats.length,
                                separatorBuilder: (_, _) => const SizedBox(height: 8),
                                itemBuilder: (context, index) {
                                  final item = chats[index];
                                  return _buildChatTile(item, auth.isManager);
                                },
                              ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    if (_searchController.text.trim().isNotEmpty) {
      return EmptyState(
        scrollable: true,
        iconData: Icons.search_off_rounded,
        accentColor: AppColors.whatsappDark,
        title: 'No Matching Chats',
        message: 'No WhatsApp conversations matched your search query.',
        actionText: 'Clear Search',
        actionIcon: Icons.clear_rounded,
        onAction: () {
          _searchController.clear();
          _onSearchChanged('');
        },
      );
    }

    if (_unreadOnly) {
      return EmptyState(
        scrollable: true,
        iconData: Icons.mark_chat_read_outlined,
        accentColor: AppColors.whatsappDark,
        title: 'All Chats Read',
        message: 'You have zero unread WhatsApp messages from prospects right now.',
        actionText: 'View All Chats',
        actionIcon: Icons.forum_outlined,
        onAction: () => _onToggleFilter(false),
      );
    }

    return EmptyState(
      scrollable: true,
      iconData: Icons.chat_bubble_outline_rounded,
      accentColor: AppColors.whatsappDark,
      title: 'No WhatsApp Conversations Yet',
      message:
          'Incoming WhatsApp property inquiries and counselor replies will appear here in real time.',
      actionText: 'Refresh Chats',
      actionIcon: Icons.refresh_rounded,
      onAction: _refreshInbox,
    );
  }

  Widget _buildChatTile(ChatInboxItemModel item, bool isManager) {
    final hasUnread = item.unreadChatCount > 0;
    final formattedTime = _formatInboxTime(item.lastMessageTime);

    return InkWell(
      onTap: () => _openChat(item),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasUnread ? AppColors.whatsappGreen.withAlpha(110) : AppColors.border,
            width: hasUnread ? 1.3 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar
            Stack(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: hasUnread
                      ? const Color(0xFFE8F5E9)
                      : AppColors.surfaceSecondary,
                  child: Text(
                    Helpers.getInitials(item.leadName),
                    style: GoogleFonts.plusJakartaSans(
                      color: hasUnread ? AppColors.whatsappDark : AppColors.primary,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (hasUnread)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.whatsappGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.leadName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (formattedTime.isNotEmpty)
                        Text(
                          formattedTime,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w500,
                            color: hasUnread ? AppColors.whatsappDark : AppColors.textTertiary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (item.isLastFromAgent) ...[
                        _buildInboxTick(item.lastMessageDeliveryStatus),
                        const SizedBox(width: 4),
                      ],
                      if (item.lastMessageType != 'text' && item.lastMessage.isNotEmpty) ...[
                        Icon(
                          item.lastMessageType == 'image'
                              ? Icons.photo_rounded
                              : (item.lastMessageType == 'audio' || item.lastMessageType == 'voice')
                                  ? Icons.mic_rounded
                                  : Icons.description_rounded,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          _resolvePreviewText(item),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w500,
                            color: hasUnread ? AppColors.textPrimary : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      if (hasUnread) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                          decoration: BoxDecoration(
                            color: AppColors.whatsappGreen,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${item.unreadChatCount}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (item.statusName.isNotEmpty)
                        StatusBadge(label: item.statusName, statusId: item.statusId),
                      if (item.phone.isNotEmpty)
                        Text(
                          item.phone,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      if (isManager &&
                          item.counselorName != null &&
                          item.counselorName!.isNotEmpty)
                        Text(
                          '• ${item.counselorName}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _resolvePreviewText(ChatInboxItemModel item) {
    if (item.lastMessage.trim().isNotEmpty) return item.lastMessage.trim();
    if (item.propertyRequirement != null && item.propertyRequirement!.isNotEmpty) {
      return 'Property: ${item.propertyRequirement}';
    }
    return 'Tap to open WhatsApp chat';
  }

  Widget _buildInboxTick(String? status) {
    switch (status?.toLowerCase()) {
      case 'read':
        return const Icon(Icons.done_all_rounded, size: 15, color: Color(0xFF34B7F1));
      case 'delivered':
        return const Icon(Icons.done_all_rounded, size: 15, color: AppColors.textTertiary);
      case 'failed':
        return const Icon(Icons.error_outline_rounded, size: 15, color: AppColors.danger);
      default:
        return const Icon(Icons.check_rounded, size: 15, color: AppColors.textTertiary);
    }
  }

  String _formatInboxTime(String raw) {
    if (raw.trim().isEmpty) return '';
    return Helpers.formatTo12Hour(raw);
  }
}
