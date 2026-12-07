import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconex_flutter/iconex_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../models/counselor_model.dart';
import '../../models/lead_model.dart';
import '../../providers/counselors_provider.dart';
import '../../providers/leads_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/shimmer_loading.dart';

class AssignLeadsScreen extends StatefulWidget {
  const AssignLeadsScreen({super.key});

  @override
  State<AssignLeadsScreen> createState() => _AssignLeadsScreenState();
}

class _AssignLeadsScreenState extends State<AssignLeadsScreen> {
  final Set<int> _selectedLeadIds = {};
  int? _selectedCounselorId;
  bool _isAssigning = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    await Future.wait([
      context.read<CounselorsProvider>().fetchPresentCounselors(),
      context.read<LeadsProvider>().fetchLeads(statusId: null, isRefresh: true),
    ]);
  }

  void _toggleSelectLead(int id) {
    setState(() {
      if (_selectedLeadIds.contains(id)) {
        _selectedLeadIds.remove(id);
      } else {
        _selectedLeadIds.add(id);
      }
    });
  }

  void _selectAll(List<LeadItem> leads) {
    setState(() {
      if (_selectedLeadIds.length == leads.length) {
        _selectedLeadIds.clear();
      } else {
        _selectedLeadIds.addAll(leads.map((e) => e.leadId));
      }
    });
  }

  Future<void> _handleAssign() async {
    if (_selectedLeadIds.isEmpty) {
      Helpers.showSnackBar(context, message: 'Please select at least one lead.', isError: true);
      return;
    }

    if (_selectedCounselorId == null) {
      Helpers.showSnackBar(context, message: 'Please select a present counselor.', isError: true);
      return;
    }

    setState(() => _isAssigning = true);

    final res = await context.read<LeadsProvider>().assignLeads(
          leadIds: _selectedLeadIds.toList(),
          counselorId: _selectedCounselorId!,
        );

    if (!mounted) return;
    setState(() => _isAssigning = false);

    if (res.success) {
      Helpers.showSnackBar(context, message: res.message, isSuccess: true);
      Navigator.of(context).pop();
    } else {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              Icon(Iconex.filled.danger, color: AppColors.danger, size: 22),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Assignment Blocked',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: Text(
            res.message,
            style: GoogleFonts.plusJakartaSans(fontSize: 13.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final counselorProv = context.watch<CounselorsProvider>();
    final leadsProv = context.watch<LeadsProvider>();
    final presentCounselors = counselorProv.presentCounselors;
    final leads = leadsProv.leads;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Assign Leads to Counselor'),
        leading: IconButton(
          icon: Icon(Iconex.light.left, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(Iconex.light.loading, color: Colors.white, size: 20),
            tooltip: 'Refresh',
            onPressed: _loadData,
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border, width: 1.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(8),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${_selectedLeadIds.length} lead(s) selected',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (leads.isNotEmpty)
                    TextButton(
                      onPressed: () => _selectAll(leads),
                      child: Text(
                        _selectedLeadIds.length == leads.length ? 'Deselect All' : 'Select All',
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              CustomButton(
                text: 'Assign Selected Leads',
                isLoading: _isAssigning,
                onPressed: _selectedLeadIds.isNotEmpty ? _handleAssign : null,
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // Counselor Selector Banner
          Container(
            padding: const EdgeInsets.all(18),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Present Counselors Only (Strict Enforcement)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                () {
                  final uniqueCounselors = <int, CounselorModel>{};
                  for (final c in presentCounselors) {
                    uniqueCounselors[c.userId] = c;
                  }
                  final counselorsList = uniqueCounselors.values.toList();
                  final isValidSelection =
                      _selectedCounselorId != null && uniqueCounselors.containsKey(_selectedCounselorId);

                  if (counselorProv.isLoadingPresent) {
                    return const ShimmerBox(width: double.infinity, height: 50, borderRadius: 12);
                  }

                  if (counselorProv.presentError != null && counselorsList.isEmpty) {
                    return NetworkErrorBanner(
                      message: counselorProv.presentError!,
                      onRetry: () => counselorProv.fetchPresentCounselors(),
                    );
                  }

                  return DropdownButtonFormField<int>(
                    key: ValueKey(isValidSelection ? _selectedCounselorId : 'none'),
                    initialValue: isValidSelection ? _selectedCounselorId : null,
                    isExpanded: true,
                    hint: Text(
                      counselorsList.isEmpty
                          ? 'No counselors present today (Punched in)'
                          : 'Select present counselor',
                      style: GoogleFonts.plusJakartaSans(fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    items: counselorsList.map((c) {
                      return DropdownMenuItem<int>(
                        value: c.userId,
                        child: Text(
                          '${c.name} (${c.empId}) • ${c.activeLeads} active leads',
                          style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() => _selectedCounselorId = val);
                    },
                  );
                }(),
              ],
            ),
          ),
          const Divider(height: 1),

          // Lead selection list
          Expanded(
            child: leadsProv.isLoadingLeads && leads.isEmpty
                ? const ShimmerLeadList(count: 5)
                : RefreshIndicator(
                    onRefresh: _loadData,
                    color: AppColors.primary,
                    child: leadsProv.leadsError != null && leads.isEmpty
                        ? EmptyState.apiError(
                            message: leadsProv.leadsError!,
                            isNetworkError: leadsProv.isLeadsNetworkError,
                            onRetry: _loadData,
                          )
                        : leads.isEmpty
                            ? EmptyState(
                                scrollable: true,
                                iconData: Icons.assignment_turned_in_outlined,
                                accentColor: AppColors.accent,
                                title: 'No Leads Available',
                                message:
                                    'There are currently no leads available in the queue to assign.',
                                actionText: 'Refresh Leads',
                                actionIcon: Icons.refresh_rounded,
                                onAction: _loadData,
                              )
                            : ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.all(16),
                                itemCount: leads.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final lead = leads[index];
                                  final isChecked = _selectedLeadIds.contains(lead.leadId);
                                  final propText =
                                      lead.propertyRequirement ?? lead.course ?? 'Property not specified';

                                  return InkWell(
                                    onTap: () => _toggleSelectLead(lead.leadId),
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: isChecked ? AppColors.accentLight : Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: isChecked ? AppColors.accent : AppColors.border,
                                          width: isChecked ? 1.6 : 1.2,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Checkbox(
                                            value: isChecked,
                                            activeColor: AppColors.accent,
                                            shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(5)),
                                            onChanged: (_) => _toggleSelectLead(lead.leadId),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  lead.leadName,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 14.5,
                                                    fontWeight: FontWeight.w800,
                                                    color: AppColors.textPrimary,
                                                  ),
                                                ),
                                                Text(
                                                  '${lead.phone} • $propText',
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: GoogleFonts.plusJakartaSans(
                                                    fontSize: 12,
                                                    color: AppColors.textSecondary,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                if (lead.counselorName != null &&
                                                    lead.counselorName!.isNotEmpty)
                                                  Text(
                                                    'Current: ${lead.counselorName}',
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: GoogleFonts.plusJakartaSans(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w600,
                                                      color: AppColors.textTertiary,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ),
          ),
        ],
      ),
    );
  }
}
