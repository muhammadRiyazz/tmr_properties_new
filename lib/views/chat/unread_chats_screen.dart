import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconex_flutter/iconex_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../models/chat_model.dart';
import '../../providers/chat_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/status_badge.dart';
import 'lead_chat_screen.dart';

class UnreadChatsScreen extends StatefulWidget {
  const UnreadChatsScreen({super.key});

  @override
  State<UnreadChatsScreen> createState() => _UnreadChatsScreenState();
}

class _UnreadChatsScreenState extends State<UnreadChatsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().fetchUnreadChats();
    });
  }

  Future<void> _openChat(UnreadChatLeadModel item) async {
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
      context.read<ChatProvider>().fetchUnreadChats();
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatProv = context.watch<ChatProvider>();
    final data = chatProv.unreadChats;
    final leads = data?.leads ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Unread WhatsApp Chats',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            if (data != null && data.totalUnreadMessages > 0)
              Text(
                '${data.totalUnreadMessages} unread message(s) from ${data.totalUnreadLeads} client(s)',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6EE7B7),
                ),
              ),
          ],
        ),
        leading: IconButton(
          icon: Icon(Iconex.light.left, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(Iconex.light.loading, color: Colors.white, size: 20),
            tooltip: 'Refresh',
            onPressed: () => chatProv.fetchUnreadChats(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: chatProv.isLoadingUnread && data == null
          ? const ShimmerLeadList(count: 5)
          : RefreshIndicator(
              onRefresh: () => chatProv.fetchUnreadChats(),
              color: AppColors.primary,
              child: chatProv.unreadError != null && leads.isEmpty
                  ? EmptyState.apiError(
                      message: chatProv.unreadError!,
                      isNetworkError: chatProv.isUnreadNetworkError,
                      onRetry: () => chatProv.fetchUnreadChats(),
                    )
                  : leads.isEmpty
                      ? EmptyState(
                          scrollable: true,
                          iconData: Icons.mark_chat_read_outlined,
                          accentColor: AppColors.whatsappDark,
                          title: 'All WhatsApp Chats Caught Up',
                          message:
                              'You have zero unread incoming messages from property prospects right now.',
                          actionText: 'Refresh Inbox',
                          actionIcon: Icons.refresh_rounded,
                          onAction: () => chatProv.fetchUnreadChats(),
                        )
                      : Column(
                          children: [
                            if (chatProv.unreadError != null)
                              NetworkErrorBanner(
                                message: chatProv.unreadError!,
                                isNetworkError: chatProv.isUnreadNetworkError,
                                onRetry: () => chatProv.fetchUnreadChats(),
                              ),
                            Expanded(
                              child: ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.all(16),
                                itemCount: leads.length,
                                separatorBuilder: (_, _) => const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final item = leads[index];
                                  return _buildUnreadCard(item);
                                },
                              ),
                            ),
                          ],
                        ),
            ),
    );
  }

  Widget _buildUnreadCard(UnreadChatLeadModel item) {
    return InkWell(
      onTap: () => _openChat(item),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.whatsappGreen.withAlpha(90),
            width: 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: const Color(0xFFE8F5E9),
              child: Text(
                Helpers.getInitials(item.leadName),
                style: GoogleFonts.plusJakartaSans(
                  color: AppColors.whatsappDark,
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
            ),
            const SizedBox(width: 12),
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
                      if (item.lastUnreadTime.isNotEmpty)
                        Text(
                          Helpers.formatTo12Hour(item.lastUnreadTime),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.whatsappDark,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.lastUnreadMessage.isNotEmpty
                              ? item.lastUnreadMessage
                              : 'New ${item.lastUnreadType} message',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.whatsappGreen,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${item.unreadChatCount}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (item.statusName.isNotEmpty)
                        StatusBadge(label: item.statusName, statusId: item.statusId),
                      if (item.counselorName != null && item.counselorName!.isNotEmpty)
                        Text(
                          'Counselor: ${item.counselorName}',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textTertiary,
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
}
