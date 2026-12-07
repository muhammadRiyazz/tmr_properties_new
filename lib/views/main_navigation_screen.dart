import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconex_flutter/iconex_flutter.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/services/notification_service.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/dashboard_provider.dart';
import '../providers/leads_provider.dart';
import 'chat/whatsapp_chats_screen.dart';
import 'counselors/counselor_list_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'leads/lead_list_screen.dart';
import 'leads/pending_leads_screen.dart';
import 'profile/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await NotificationService.instance.requestPermissions();
      if (!mounted) return;
      NotificationService.instance.syncFcmTokenWithBackend();
      NotificationService.instance.consumePendingNotificationNavigation();
      NotificationService.instance.onForegroundData = _handleForegroundNotification;
      context.read<ChatProvider>().fetchChatsInbox();
    });
  }

  @override
  void dispose() {
    NotificationService.instance.onForegroundData = null;
    super.dispose();
  }

  void _handleForegroundNotification(Map<String, dynamic> data) {
    if (!mounted) return;
    final type = (data['type'] ?? '').toString().toLowerCase();
    final leadId = int.tryParse((data['lead_id'] ?? data['leadId'] ?? '').toString());
    final chatProv = context.read<ChatProvider>();

    context.read<DashboardProvider>().fetchDashboard();

    if (type.contains('whatsapp') || type.contains('chat')) {
      // If user is currently inside that exact chat screen, immediately pull new messages!
      if (leadId != null &&
          leadId > 0 &&
          NotificationService.instance.activeChatLeadId == leadId) {
        chatProv.pollNewMessages(leadId, chatProv.latestMessageId);
      }
      chatProv.fetchChatsInbox();
      context.read<LeadsProvider>().fetchLeads(isRefresh: true);
    } else {
      context.read<LeadsProvider>().fetchLeads(isRefresh: true);
      context.read<LeadsProvider>().fetchPendingLeads();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final unreadCount = context.watch<ChatProvider>().totalUnreadMessages;
    final isManager = auth.isManager;

    final List<Widget> screens = isManager
        ? const [
            DashboardScreen(),
            LeadListScreen(),
            WhatsappChatsScreen(),
            CounselorListScreen(),
            ProfileScreen(),
          ]
        : const [
            DashboardScreen(),
            LeadListScreen(),
            PendingLeadsScreen(),
            WhatsappChatsScreen(),
            ProfileScreen(),
          ];

    final safeIndex = _currentIndex.clamp(0, screens.length - 1);

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            indicatorColor: AppColors.primary.withAlpha(14),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final isSelected = states.contains(WidgetState.selected);
              return GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: safeIndex,
            onDestinationSelected: (idx) {
              setState(() {
                _currentIndex = idx;
              });
            },
            backgroundColor: Colors.white,
            elevation: 0,
            height: 66,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              NavigationDestination(
                icon: Icon(Iconex.light.graph, color: AppColors.textSecondary, size: 22),
                selectedIcon: Icon(Iconex.filled.graph, color: AppColors.primary, size: 22),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Iconex.light.folder, color: AppColors.textSecondary, size: 22),
                selectedIcon: Icon(Iconex.filled.folder, color: AppColors.primary, size: 22),
                label: 'Leads',
              ),
              if (!isManager)
                NavigationDestination(
                  icon: Icon(Iconex.light.danger, color: AppColors.textSecondary, size: 22),
                  selectedIcon: Icon(Iconex.filled.danger, color: AppColors.primary, size: 22),
                  label: 'Overdue',
                ),
              NavigationDestination(
                icon: _buildChatsNavIcon(unreadCount, selected: false),
                selectedIcon: _buildChatsNavIcon(unreadCount, selected: true),
                label: 'Chats',
              ),
              if (isManager)
                NavigationDestination(
                  icon: Icon(Iconex.light.users, color: AppColors.textSecondary, size: 22),
                  selectedIcon: Icon(Iconex.filled.users, color: AppColors.primary, size: 22),
                  label: 'Team',
                ),
              NavigationDestination(
                icon: Icon(Iconex.light.moreSquare, color: AppColors.textSecondary, size: 22),
                selectedIcon: Icon(Iconex.filled.moreSquare, color: AppColors.primary, size: 22),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatsNavIcon(int unreadCount, {required bool selected}) {
    final icon = Icon(
      selected ? Icons.chat_rounded : Icons.chat_bubble_outline_rounded,
      color: selected ? AppColors.whatsappDark : AppColors.textSecondary,
      size: 22,
    );
    if (unreadCount <= 0) return icon;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(
          right: -8,
          top: -5,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
            decoration: BoxDecoration(
              color: AppColors.whatsappGreen,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white, width: 1.2),
            ),
            child: Text(
              unreadCount > 99 ? '99+' : '$unreadCount',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 9,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
