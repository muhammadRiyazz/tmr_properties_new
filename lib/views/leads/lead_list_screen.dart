import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconex_flutter/iconex_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../models/lead_model.dart';
import '../../models/master_data_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../providers/leads_provider.dart';
import '../chat/lead_chat_screen.dart';
import '../chat/whatsapp_chats_screen.dart';
import '../widgets/empty_state.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/status_badge.dart';
import 'assign_leads_screen.dart';
import 'create_lead_screen.dart';
import 'lead_detail_screen.dart';
import 'pending_leads_screen.dart';

class LeadListScreen extends StatefulWidget {
  const LeadListScreen({super.key});

  @override
  State<LeadListScreen> createState() => _LeadListScreenState();
}

class _LeadListScreenState extends State<LeadListScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  dynamic _selectedStatusId; // null = All Leads (no status_id query param)
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshAll();
    });
  }

  Future<void> _refreshAll() async {
    final leadsProv = context.read<LeadsProvider>();
    final chatProv = context.read<ChatProvider>();
    await Future.wait([
      leadsProv.fetchLeads(statusId: _selectedStatusId, isRefresh: true),
      leadsProv.fetchMasterData(),
      chatProv.fetchChatsInbox(),
    ]);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;
      if (currentScroll >= maxScroll - 200) {
        context.read<LeadsProvider>().loadMoreLeads();
      }
    }
  }

  void _onSearchChanged(String val) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      _onSearch(val);
    });
    setState(() {}); // refresh clear button visibility
  }

  void _onSearch(String val) {
    context.read<LeadsProvider>().fetchLeads(
          statusId: _selectedStatusId,
          search: val.trim(),
          isRefresh: true,
        );
  }

  void _onSelectStatus(dynamic statusId) {
    setState(() {
      _selectedStatusId = statusId;
    });
    context.read<LeadsProvider>().fetchLeads(
          statusId: statusId,
          search: _searchController.text.trim(),
          isRefresh: true,
        );
  }

  void _resetFilters() {
    _searchController.clear();
    _onSelectStatus(null);
  }

  List<Map<String, dynamic>> _getStatusFilters(MasterDataModel? master) {
    final list = <Map<String, dynamic>>[
      {'id': null, 'name': 'All Leads'},
    ];
    if (master != null && master.statuses.isNotEmpty) {
      for (final s in master.statuses) {
        list.add({'id': s.id, 'name': s.name});
      }
    } else {
      list.addAll(const [
        {'id': 1, 'name': 'Pending'},
        {'id': 2, 'name': 'Assigned'},
        {'id': 49, 'name': 'Intrested'},
        {'id': 53, 'name': 'Will Inform'},
        {'id': 55, 'name': 'Registration completed'},
        {'id': 20, 'name': 'Not Interested'},
      ]);
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final leadsProv = context.watch<LeadsProvider>();
    final chatProv = context.watch<ChatProvider>();
    final statusFilters = _getStatusFilters(leadsProv.masterData);
    final unreadCount = chatProv.totalUnreadMessages;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          auth.isManager ? 'Leads Portfolio' : 'My Active Leads',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.mark_chat_unread_outlined, color: Colors.white, size: 22),
                tooltip: 'Unread WhatsApp Chats',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const WhatsappChatsScreen(initialUnreadOnly: true),
                    ),
                  ).then((_) {
                    if (mounted) _refreshAll();
                  });
                },
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 6,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      unreadCount > 99 ? '99+' : '$unreadCount',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (auth.isManager) ...[
            IconButton(
              icon: Icon(Iconex.light.danger, color: Colors.white, size: 21),
              tooltip: 'Overdue Leads',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PendingLeadsScreen()),
                );
              },
            ),
            IconButton(
              icon: Icon(Iconex.light.swap, color: Colors.white, size: 22),
              tooltip: 'Assign Leads',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AssignLeadsScreen()),
                );
              },
            ),
          ],
          IconButton(
            icon: Icon(Iconex.light.loading, color: Colors.white, size: 20),
            tooltip: 'Refresh',
            onPressed: _refreshAll,
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        elevation: 2,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        icon: const Icon(Icons.add_rounded, size: 20),
        label: Text(
          'New Lead',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, letterSpacing: 0.1),
        ),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateLeadScreen()),
          );
        },
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                onSubmitted: _onSearch,
                style: GoogleFonts.plusJakartaSans(fontSize: 13.5, fontWeight: FontWeight.w500),
                decoration: InputDecoration(
                  filled: false,
                  hintText: 'Search by client name, phone or property...',
                  hintStyle: GoogleFonts.plusJakartaSans(fontSize: 12.5, color: AppColors.textTertiary),
                  prefixIcon: Icon(Iconex.light.search, size: 20, color: AppColors.textSecondary),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            _onSearch('');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
            ),
          ),

          // Status Filter Tabs
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: statusFilters.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = statusFilters[index];
                final isSelected = _selectedStatusId?.toString() == filter['id']?.toString();
                return ChoiceChip(
                  label: Text(filter['name']),
                  selected: isSelected,
                  onSelected: (_) => _onSelectStatus(filter['id']),
                  selectedColor: AppColors.primary,
                  backgroundColor: Colors.white,
                  labelStyle: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.textSecondary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : AppColors.border,
                      width: 1.2,
                    ),
                  ),
                  showCheckmark: false,
                );
              },
            ),
          ),

          // Leads Count & Status Indicator
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    _selectedStatusId == null
                        ? 'All Property Prospects'
                        : 'Filtered: ${_getStatusName(_selectedStatusId, statusFilters)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  leadsProv.totalRecords > 0
                      ? '${leadsProv.leads.length} of ${leadsProv.totalRecords} leads'
                      : '${leadsProv.leads.length} leads',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),

          if (leadsProv.leadsError != null && leadsProv.leads.isNotEmpty)
            NetworkErrorBanner(
              message: leadsProv.leadsError!,
              isNetworkError: leadsProv.isLeadsNetworkError,
              onRetry: _refreshAll,
            ),

          // Lead List with Infinite Pagination
          Expanded(
            child: leadsProv.isLoadingLeads && leadsProv.leads.isEmpty
                ? const ShimmerLeadList(count: 6)
                : RefreshIndicator(
                    onRefresh: _refreshAll,
                    color: AppColors.primary,
                    child: leadsProv.leadsError != null && leadsProv.leads.isEmpty
                        ? EmptyState.apiError(
                            message: leadsProv.leadsError!,
                            isNetworkError: leadsProv.isLeadsNetworkError,
                            onRetry: _refreshAll,
                          )
                        : leadsProv.leads.isEmpty
                            ? _buildEmptyLeadsState()
                            : ListView.separated(
                                controller: _scrollController,
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                                itemCount: leadsProv.leads.length +
                                    (leadsProv.isLoadingMore ||
                                            leadsProv.loadMoreError != null ||
                                            (!leadsProv.hasMore && leadsProv.leads.length >= 20)
                                        ? 1
                                        : 0),
                                separatorBuilder: (context, index) => const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  if (index >= leadsProv.leads.length) {
                                    if (leadsProv.isLoadingMore) {
                                      return const ShimmerPaginationItem();
                                    } else if (leadsProv.loadMoreError != null) {
                                      return NetworkErrorBanner(
                                        message: leadsProv.loadMoreError!,
                                        isNetworkError: true,
                                        onRetry: () => leadsProv.loadMoreLeads(),
                                      );
                                    } else {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 20),
                                        child: Center(
                                          child: Text(
                                            'Showing all ${leadsProv.leads.length} leads',
                                            style: GoogleFonts.plusJakartaSans(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textTertiary,
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                  }

                                  final lead = leadsProv.leads[index];
                                  return _buildLeadCard(lead, auth.isManager);
                                },
                              ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyLeadsState() {
    final isFiltering = _selectedStatusId != null || _searchController.text.trim().isNotEmpty;
    if (isFiltering) {
      return EmptyState(
        scrollable: true,
        iconData: Icons.search_off_rounded,
        accentColor: AppColors.accent,
        title: 'No Matching Leads Found',
        message:
            'We could not find any property prospects matching your current search or status filter.',
        actionText: 'Reset Filters',
        actionIcon: Icons.filter_alt_off_rounded,
        onAction: _resetFilters,
        secondaryActionText: 'Add New Lead',
        onSecondaryAction: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateLeadScreen()),
          );
        },
      );
    }

    return EmptyState(
      scrollable: true,
      iconData: Icons.home_work_outlined,
      accentColor: AppColors.primary,
      title: 'No Property Leads Yet',
      message:
          'Your TMR Properties pipeline is currently empty. Add your first property inquiry to start tracking calls, site visits, and WhatsApp chats.',
      actionText: 'Add Property Lead',
      actionIcon: Icons.add_rounded,
      onAction: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CreateLeadScreen()),
        );
      },
    );
  }

  String _getStatusName(dynamic id, List<Map<String, dynamic>> filters) {
    if (id == null) return 'All';
    for (final f in filters) {
      if (f['id']?.toString() == id.toString()) {
        return f['name']?.toString() ?? 'Status $id';
      }
    }
    return 'Status $id';
  }

  Widget _buildLeadCard(LeadItem lead, bool isManager) {
    final propertyDisplay = lead.propertyRequirement ?? lead.course;
    final hasDate = lead.createdDate != null && lead.createdDate!.isNotEmpty;
    final hasTime = lead.createdTime != null && lead.createdTime!.isNotEmpty;

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LeadDetailScreen(leadId: lead.leadId),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top: Name + Status Badge
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lead.leadName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.2,
                        ),
                      ),
                      if (propertyDisplay != null && propertyDisplay.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(Icons.home_work_outlined, size: 14, color: AppColors.accent),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                propertyDisplay,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.accent,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(
                  label: lead.statusName,
                  statusId: lead.statusId,
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Date & 12-Hour Time + Location & Source pills
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (hasDate || hasTime)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Iconex.light.calendar, size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            hasDate && hasTime
                                ? '${lead.createdDate} • ${lead.createdTime}'
                                : (hasDate ? lead.createdDate! : lead.createdTime!),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (lead.city != null && lead.city!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Iconex.light.location, size: 13, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            lead.city!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (lead.sourceName != null && lead.sourceName!.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSecondary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      lead.sourceName!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 12),

            // Bottom: Assigned Counselor + Actions
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Assigned Counselor',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10.5,
                          color: AppColors.textTertiary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lead.counselorName != null && lead.counselorName!.isNotEmpty
                            ? lead.counselorName!
                            : 'Unassigned',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: lead.counselorName != null && lead.counselorName!.isNotEmpty
                              ? AppColors.textPrimary
                              : AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                ),

                // Fast Action Buttons
                if (lead.phone.isNotEmpty)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () async {
                          final uri = Uri.parse('tel:${lead.phone}');
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri);
                          }
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.successLight,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Iconex.light.call, color: AppColors.success, size: 16),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => LeadChatScreen(
                                    leadId: lead.leadId,
                                    leadName: lead.leadName,
                                    phone: lead.phone,
                                  ),
                                ),
                              ).then((_) {
                                if (mounted) _refreshAll();
                              });
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.chat_bubble_outline_rounded,
                                color: Color(0xFF2E7D32),
                                size: 16,
                              ),
                            ),
                          ),
                          if (lead.unreadChatCount > 0)
                            Positioned(
                              right: -5,
                              top: -5,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppColors.danger,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${lead.unreadChatCount}',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
