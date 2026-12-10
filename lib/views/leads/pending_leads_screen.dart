import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconex_flutter/iconex_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../models/lead_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/leads_provider.dart';
import '../chat/lead_chat_screen.dart';
import '../widgets/empty_state.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/status_badge.dart';
import 'lead_detail_screen.dart';

class PendingLeadsScreen extends StatefulWidget {
  const PendingLeadsScreen({super.key});

  @override
  State<PendingLeadsScreen> createState() => _PendingLeadsScreenState();
}

class _PendingLeadsScreenState extends State<PendingLeadsScreen> {
  int _overdueFilter = 0; // 0 = all pending/overdue, 1 = critical overdue only
  final _searchController = TextEditingController();
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refresh();
    });
  }

  Future<void> _refresh() {
    return context.read<LeadsProvider>().fetchPendingLeads(
          overdueOnly: _overdueFilter,
          search: _searchController.text.trim(),
        );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onToggleFilter(int val) {
    setState(() {
      _overdueFilter = val;
    });
    context.read<LeadsProvider>().fetchPendingLeads(
          overdueOnly: val,
          search: _searchController.text.trim(),
        );
  }

  void _onSearchChanged(String val) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      context.read<LeadsProvider>().fetchPendingLeads(
            overdueOnly: _overdueFilter,
            search: val.trim(),
          );
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final leadsProv = context.watch<LeadsProvider>();
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Overdue Leads',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Iconex.light.loading,
              color: Colors.white,
              size: 20,
            ),
            tooltip: 'Refresh',
            onPressed: _refresh,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Filter Toggle Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            color: Colors.white,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceSecondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _onToggleFilter(0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
                        decoration: BoxDecoration(
                          color: _overdueFilter == 0 ? Colors.white : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                          border: _overdueFilter == 0
                              ? Border.all(color: AppColors.border, width: 0.8)
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            'All Pending (${leadsProv.totalPending})',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: _overdueFilter == 0 ? FontWeight.w700 : FontWeight.w600,
                              color: _overdueFilter == 0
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
                      onTap: () => _onToggleFilter(1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
                        decoration: BoxDecoration(
                          color: _overdueFilter == 1 ? AppColors.danger : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Iconex.filled.danger,
                                size: 14,
                                color: _overdueFilter == 1 ? Colors.white : AppColors.danger,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  'Critical (${leadsProv.overdueCount})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: _overdueFilter == 1 ? Colors.white : AppColors.danger,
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
          ),
          const Divider(height: 1),

          // Search Field
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border, width: 1),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                onSubmitted: (v) => leadsProv.fetchPendingLeads(
                  overdueOnly: _overdueFilter,
                  search: v.trim(),
                ),
                style: GoogleFonts.plusJakartaSans(fontSize: 13.5),
                decoration: InputDecoration(
                  filled: false,
                  hintText: 'Search overdue leads by name or phone...',
                  hintStyle: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    color: AppColors.textTertiary,
                  ),
                  prefixIcon: Icon(
                    Iconex.light.search,
                    size: 18,
                    color: AppColors.textSecondary,
                  ),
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
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),

          if (leadsProv.pendingError != null && leadsProv.pendingLeads.isNotEmpty)
            NetworkErrorBanner(
              message: leadsProv.pendingError!,
              isNetworkError: leadsProv.isPendingNetworkError,
              onRetry: _refresh,
            ),

          // List
          Expanded(
            child: leadsProv.isLoadingPending && leadsProv.pendingLeads.isEmpty
                ? const ShimmerLeadList(count: 5)
                : RefreshIndicator(
                    onRefresh: _refresh,
                    color: AppColors.primary,
                    child: leadsProv.pendingError != null && leadsProv.pendingLeads.isEmpty
                        ? EmptyState.apiError(
                            message: leadsProv.pendingError!,
                            isNetworkError: leadsProv.isPendingNetworkError,
                            onRetry: _refresh,
                          )
                        : leadsProv.pendingLeads.isEmpty
                            ? EmptyState(
                                scrollable: true,
                                iconData: Icons.verified_outlined,
                                accentColor: AppColors.success,
                                title: _overdueFilter == 1
                                    ? 'Zero Critical Overdue Leads'
                                    : 'All Follow-ups Up to Date',
                                message: _overdueFilter == 1
                                    ? 'Great work! None of your property prospects are critically overdue.'
                                    : 'Every assigned property lead has been contacted and updated.',
                                actionText: 'Refresh Leads',
                                actionIcon: Icons.refresh_rounded,
                                onAction: _refresh,
                              )
                            : ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.all(16),
                                itemCount: leadsProv.pendingLeads.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final lead = leadsProv.pendingLeads[index];
                                  return _buildPendingCard(lead, auth.isManager);
                                },
                              ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingCard(PendingLeadItem lead, bool isManager) {
    final propertyDisplay = lead.propertyRequirement ?? lead.course;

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
          border: Border.all(
            color: lead.isOverdue ? AppColors.danger.withAlpha(80) : AppColors.border,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                        Text(
                          propertyDisplay,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                StatusBadge.overdue(
                  isOverdue: lead.isOverdue,
                  daysText: lead.daysPending,
                ),
              ],
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Icon(
                  Iconex.light.calendar,
                  size: 14,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Assigned: ${lead.assignedDate ?? ''} ${lead.assignedTime ?? ''}'.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),

            if (isManager && lead.counselorName != null && lead.counselorName!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    Iconex.light.users,
                    size: 14,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      'Counselor: ${lead.counselorName} (${lead.counselorEmpId ?? ''})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: ElevatedButton.icon(
                    onPressed: () => Helpers.makePhoneCall(
                      lead.phone,
                      context: context,
                    ),
                    icon: Icon(Iconex.filled.call, size: 13),
                    label: Text(
                      'Call Now',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 3,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => LeadChatScreen(
                            leadId: lead.leadId,
                            leadName: lead.leadName,
                            phone: lead.phone,
                          ),
                        ),
                      ).then((_) {
                        if (mounted) _refresh();
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.whatsappDark,
                      side: BorderSide(
                        color: AppColors.whatsappGreen.withAlpha(120),
                        width: 1.2,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Iconex.filled.messageSquare,
                          size: 13,
                          color: AppColors.whatsappDark,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'WhatsApp',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.whatsappDark,
                            ),
                          ),
                        ),
                        if (lead.unreadChatCount > 0) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppColors.whatsappGreen,
                              borderRadius: BorderRadius.circular(8),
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
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 2,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => LeadDetailScreen(leadId: lead.leadId),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              'Details',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 3),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 11,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
