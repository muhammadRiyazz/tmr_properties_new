import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconex_flutter/iconex_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../models/lead_model.dart';
import '../../models/master_data_model.dart';
import '../../providers/leads_provider.dart';
import '../chat/lead_chat_screen.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/empty_state.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/status_badge.dart';

class LeadDetailScreen extends StatefulWidget {
  final int leadId;
  const LeadDetailScreen({super.key, required this.leadId});

  @override
  State<LeadDetailScreen> createState() => _LeadDetailScreenState();
}

class _LeadDetailScreenState extends State<LeadDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDetail();
    });
  }

  Future<void> _loadDetail() async {
    final leadsProv = context.read<LeadsProvider>();
    await Future.wait([
      leadsProv.fetchLeadDetail(widget.leadId),
      leadsProv.fetchMasterData(),
    ]);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Dialog: Update Status
  void _showUpdateStatusDialog(LeadDetailModel lead) {
    String? selectedStatus = lead.statusId?.toString();
    final descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            final master = context.watch<LeadsProvider>().masterData;
            final rawStatuses = master?.statuses ?? [];

            final statusMap = <String, StatusMasterModel>{};
            for (final s in rawStatuses) {
              if (s.id.isNotEmpty) statusMap[s.id] = s;
            }

            final currentStatusStr = selectedStatus ?? lead.statusId?.toString() ?? '';
            if (currentStatusStr.isNotEmpty && !statusMap.containsKey(currentStatusStr)) {
              statusMap[currentStatusStr] = StatusMasterModel(
                id: currentStatusStr,
                name: lead.statusName.isNotEmpty ? lead.statusName : 'Current Status ($currentStatusStr)',
              );
            }

            final statuses = statusMap.values.toList();
            final hasMatch = statuses.any((s) => s.id == selectedStatus);
            final effectiveValue = hasMatch
                ? selectedStatus
                : (statuses.isNotEmpty ? statuses.first.id : null);

            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Update Lead Status',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 22),
                        onPressed: () => Navigator.of(modalCtx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Select New Status',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    key: ValueKey(effectiveValue ?? 'none'),
                    initialValue: effectiveValue,
                    isExpanded: true,
                    hint: Text(
                      statuses.isEmpty ? 'No statuses available' : 'Select Status',
                      style: GoogleFonts.plusJakartaSans(fontSize: 13),
                    ),
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    items: statuses.map((s) {
                      return DropdownMenuItem<String>(
                        value: s.id,
                        child: Text(s.name, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setModalState(() {
                        selectedStatus = val;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: descController,
                    label: 'Description / Follow-up Note',
                    hint: 'e.g. Client confirmed site visit for Saturday morning.',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    text: 'Confirm Status Update',
                    onPressed: () async {
                      Navigator.of(modalCtx).pop();
                      final leadsProv = context.read<LeadsProvider>();
                      final res = await leadsProv.updateLeadStatus(
                        leadId: widget.leadId,
                        statusId: effectiveValue ?? selectedStatus,
                        description: descController.text,
                      );
                      if (!mounted) return;
                      Helpers.showSnackBar(
                        context,
                        message: res.message,
                        isSuccess: res.success,
                        isError: !res.success,
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Dialog: Add Note
  void _showAddNoteDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add Property Note',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: titleController,
                label: 'Note Title',
                hint: 'e.g. Budget & Property Discussion',
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: descController,
                label: 'Detailed Content',
                hint: 'Client budget 85-95 Lakhs, preferred location, 3 BHK / Villa requirements...',
                maxLines: 4,
              ),
              const SizedBox(height: 22),
              CustomButton(
                text: 'Save Note',
                onPressed: () async {
                  if (titleController.text.trim().isEmpty) {
                    Helpers.showSnackBar(context, message: 'Please enter a note title.', isError: true);
                    return;
                  }
                  Navigator.of(ctx).pop();
                  final res = await context.read<LeadsProvider>().addNote(
                        leadId: widget.leadId,
                        title: titleController.text.trim(),
                        description: descController.text.trim(),
                      );
                  if (mounted) {
                    Helpers.showSnackBar(
                      context,
                      message: res.message,
                      isSuccess: res.success,
                      isError: !res.success,
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Dialog: Add Event / Site Visit
  void _showAddEventDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    String category = 'High';
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = const TimeOfDay(hour: 11, minute: 0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Schedule Site Visit / Event',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: nameController,
                    label: 'Site Visit / Event Title',
                    hint: 'e.g. Site Visit at Marine Drive',
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    controller: descController,
                    label: 'Description',
                    hint: 'e.g. Client will visit Kochi property site with family at 11:00 AM',
                    maxLines: 2,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final d = await showDatePicker(
                              context: modalCtx,
                              initialDate: selectedDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (d != null) {
                              setModalState(() => selectedDate = d);
                            }
                          },
                          icon: const Icon(Icons.calendar_today_rounded, size: 15),
                          label: Text(
                            '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final t = await showTimePicker(
                              context: modalCtx,
                              initialTime: selectedTime,
                            );
                            if (t != null) {
                              setModalState(() => selectedTime = t);
                            }
                          },
                          icon: const Icon(Icons.access_time_rounded, size: 15),
                          label: Text(
                            selectedTime.format(modalCtx),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  CustomButton(
                    text: 'Confirm Schedule',
                    onPressed: () async {
                      if (nameController.text.trim().isEmpty) {
                        Helpers.showSnackBar(context, message: 'Please enter a site visit title.', isError: true);
                        return;
                      }
                      Navigator.of(modalCtx).pop();
                      final formattedDate =
                          '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')} ${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}:00';

                      final leadsProv = context.read<LeadsProvider>();
                      final res = await leadsProv.addEvent(
                        leadId: widget.leadId,
                        name: nameController.text.trim(),
                        description: descController.text.trim(),
                        category: category,
                        startDate: formattedDate,
                      );
                      if (!mounted) return;
                      Helpers.showSnackBar(
                        context,
                        message: res.message,
                        isSuccess: res.success,
                        isError: !res.success,
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Dialog: Log Call
  void _showLogCallDialog(LeadDetailModel lead) {
    final durationController = TextEditingController(text: '02:30');
    final descController = TextEditingController(text: 'Property follow-up discussion.');
    dynamic selectedStatus = lead.statusId;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 24,
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Log Phone Call Feedback',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: durationController,
                    label: 'Call Duration (mm:ss)',
                    hint: '02:30',
                  ),
                  const SizedBox(height: 14),
                  CustomTextField(
                    controller: descController,
                    label: 'Call Notes / Feedback',
                    hint: 'Discussed property pricing, floor plans, and site visit schedule...',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 22),
                  CustomButton(
                    text: 'Save Call Log',
                    onPressed: () async {
                      Navigator.of(modalCtx).pop();
                      final now = DateTime.now();
                      final dateStr =
                          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
                      final timeStr =
                          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:00';

                      final leadsProv = context.read<LeadsProvider>();
                      final res = await leadsProv.addCallLog(
                        leadId: widget.leadId,
                        callDuration: durationController.text.trim(),
                        callStatus: selectedStatus,
                        description: descController.text.trim(),
                        callCreatedDate: dateStr,
                        callCreatedTime: timeStr,
                      );
                      if (!mounted) return;
                      Helpers.showSnackBar(
                        context,
                        message: res.message,
                        isSuccess: res.success,
                        isError: !res.success,
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Dialog: Add Alternate Phone
  void _showAddAltPhoneDialog() {
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Add Alternate Phone',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800),
        ),
        content: CustomTextField(
          controller: phoneController,
          label: 'Alternate Mobile',
          hint: '9447112233',
          keyboardType: TextInputType.phone,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (phoneController.text.trim().isEmpty) return;
              Navigator.of(ctx).pop();
              final res = await context.read<LeadsProvider>().addAlternatePhone(
                    leadId: widget.leadId,
                    altPhone: phoneController.text.trim(),
                  );
              if (mounted) {
                Helpers.showSnackBar(
                  context,
                  message: res.message,
                  isSuccess: res.success,
                  isError: !res.success,
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final leadsProv = context.watch<LeadsProvider>();
    final lead = leadsProv.currentLeadDetail;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          (lead?.leadName != null && lead!.leadName.trim().isNotEmpty)
              ? lead.leadName
              : 'Lead Details',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: Icon(Iconex.light.left, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(Iconex.light.loading, size: 20, color: Colors.white),
            tooltip: 'Refresh',
            onPressed: _loadDetail,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: leadsProv.isLoadingDetail && (lead == null || lead.leadId != widget.leadId)
          ? const ShimmerLeadDetail()
          : lead == null
              ? RefreshIndicator(
                  onRefresh: _loadDetail,
                  color: AppColors.primary,
                  child: EmptyState.apiError(
                    title: 'Could Not Load Lead',
                    message: leadsProv.detailError ?? 'Lead details are currently unavailable.',
                    isNetworkError: leadsProv.isDetailNetworkError,
                    onRetry: _loadDetail,
                    scrollable: true,
                  ),
                )
              : NestedScrollView(
                  headerSliverBuilder: (context, innerBoxIsScrolled) {
                    return [
                      if (leadsProv.detailError != null)
                        SliverToBoxAdapter(
                          child: NetworkErrorBanner(
                            message: leadsProv.detailError!,
                            isNetworkError: leadsProv.isDetailNetworkError,
                            onRetry: _loadDetail,
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: _buildHeaderCard(lead),
                      ),
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _SliverTabBarDelegate(
                          TabBar(
                            controller: _tabController,
                            indicatorColor: AppColors.primary,
                            indicatorWeight: 3,
                            labelColor: AppColors.primary,
                            unselectedLabelColor: AppColors.textSecondary,
                            labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                            labelStyle: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                            unselectedLabelStyle: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                            tabs: [
                              const Tab(text: 'Timeline'),
                              Tab(text: 'Calls (${lead.calls.length})'),
                              Tab(text: 'Notes (${lead.notes.length})'),
                              Tab(text: 'Visits (${lead.events.length})'),
                            ],
                          ),
                        ),
                      ),
                    ];
                  },
                  body: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildTimelineTab(lead),
                      _buildCallsTab(lead),
                      _buildNotesTab(lead),
                      _buildEventsTab(lead),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeaderCard(LeadDetailModel lead) {
    final propertyText = lead.propertyRequirement ?? lead.course ?? 'Property requirement not specified';

    return Container(
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1),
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
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.home_work_outlined, size: 14, color: AppColors.accent),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            propertyText,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () => _showUpdateStatusDialog(lead),
                borderRadius: BorderRadius.circular(20),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StatusBadge(label: lead.statusName, statusId: lead.statusId),
                    const SizedBox(width: 2),
                    const Icon(Icons.arrow_drop_down, size: 20, color: AppColors.textSecondary),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Phones (overflow-safe Wrap)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Iconex.filled.call, size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                    lead.phone,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              if (lead.altPhone != null && lead.altPhone!.isNotEmpty)
                Text(
                  '• Alt: ${lead.altPhone}',
                  style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary),
                )
              else
                GestureDetector(
                  onTap: _showAddAltPhoneDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.accentLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '+ Alt Phone',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          if ((lead.city != null && lead.city!.isNotEmpty) ||
              (lead.address != null && lead.address!.isNotEmpty)) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(Iconex.filled.location, size: 14, color: AppColors.textSecondary),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    [lead.address, lead.city, lead.state]
                        .where((s) => s != null && s.trim().isNotEmpty)
                        .join(', '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),

          // Quick Direct Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final launched = await Helpers.makePhoneCall(
                      lead.phone,
                      context: context,
                    );
                    if (launched && mounted) {
                      _showLogCallDialog(lead);
                    }
                  },
                  icon: Icon(Iconex.filled.call, size: 15),
                  label: Text(
                    'Call & Log',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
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
                      if (mounted) _loadDetail();
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.whatsappDark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Iconex.filled.messageSquare, size: 15),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'WhatsApp Chat',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (lead.unreadChatCount > 0) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: AppColors.whatsappGreen,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${lead.unreadChatCount}',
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
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 1. Timeline Tab
  Widget _buildTimelineTab(LeadDetailModel lead) {
    if (lead.timeline.isEmpty) {
      return const EmptyState(
        scrollable: true,
        compact: true,
        iconData: Icons.timeline_rounded,
        accentColor: AppColors.accent,
        title: 'No Activity Yet',
        message: 'Calls, WhatsApp chats, site visits, and status updates for this lead will appear here.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: lead.timeline.length,
      itemBuilder: (context, index) {
        final item = lead.timeline[index];
        final isLast = index == lead.timeline.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: AppColors.border,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border, width: 1.2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${item.createdDate ?? ''} ${item.createdTime ?? ''}'.trim(),
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item.description,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // 2. Calls Tab
  Widget _buildCallsTab(LeadDetailModel lead) {
    final validCalls = lead.calls.where((c) => !c.isEmptyLog).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Recorded Call History (${validCalls.length})',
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
              InkWell(
                onTap: () => _showLogCallDialog(lead),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add_rounded, size: 16, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        'Log Call',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: validCalls.isEmpty
              ? EmptyState(
                  scrollable: true,
                  compact: true,
                  iconData: Icons.call_outlined,
                  accentColor: AppColors.success,
                  title: 'No Calls Logged Yet',
                  message: 'Log your phone outreach and client feedback after speaking with ${lead.leadName}.',
                  actionText: 'Log First Call',
                  actionIcon: Icons.add_call,
                  onAction: () => _showLogCallDialog(lead),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  itemCount: validCalls.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final call = validCalls[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border, width: 1.2),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.successLight,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Iconex.filled.call, color: AppColors.success, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  call.description ?? 'Call Outreach',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Duration: ${call.callDuration ?? '00:00'} • ${call.callCreatedDate ?? ''} ${call.callCreatedTime ?? ''}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                if (call.audioPath != null && call.audioPath!.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.accentLight,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Iconex.filled.play, size: 12, color: AppColors.accent),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Recording Audio Available',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.accent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // 3. Notes Tab
  Widget _buildNotesTab(LeadDetailModel lead) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Internal Notes & Budget (${lead.notes.length})',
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
              InkWell(
                onTap: _showAddNoteDialog,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add_rounded, size: 16, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        'Add Note',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: lead.notes.isEmpty
              ? EmptyState(
                  scrollable: true,
                  compact: true,
                  iconData: Icons.note_alt_outlined,
                  accentColor: AppColors.purple,
                  title: 'No Notes Added Yet',
                  message: 'Record client budget expectations, preferred property locations, and remarks.',
                  actionText: 'Add Note',
                  actionIcon: Icons.edit_note_rounded,
                  onAction: _showAddNoteDialog,
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  itemCount: lead.notes.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final note = lead.notes[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border, width: 1.2),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  note.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${note.createdDate ?? ''} ${note.createdTime ?? ''}'.trim(),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 11,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            note.description,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // 4. Events / Site Visits Tab
  Widget _buildEventsTab(LeadDetailModel lead) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Site Visits & Appointments (${lead.events.length})',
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
              InkWell(
                onTap: _showAddEventDialog,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add_rounded, size: 16, color: AppColors.primary),
                      const SizedBox(width: 4),
                      Text(
                        'Schedule',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: lead.events.isEmpty
              ? EmptyState(
                  scrollable: true,
                  compact: true,
                  iconData: Icons.villa_outlined,
                  accentColor: AppColors.gold,
                  title: 'No Site Visits Scheduled',
                  message: 'Book a property tour, site visit, or follow-up reminder with this client.',
                  actionText: 'Schedule Site Visit',
                  actionIcon: Icons.event_available_rounded,
                  onAction: _showAddEventDialog,
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  itemCount: lead.events.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final event = lead.events[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border, width: 1.2),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.goldLight,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Iconex.filled.calendar, color: AppColors.gold, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  event.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                if (event.description != null &&
                                    event.description!.trim().isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    event.description!,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    if (event.startDate != null &&
                                        event.startDate!.trim().isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: AppColors.accentLight,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          'Date: ${event.startDate}',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.accent,
                                          ),
                                        ),
                                      ),
                                    if (event.category != null && event.category!.trim().isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: AppColors.goldLight,
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          event.category!,
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.gold,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  _SliverTabBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: AppColors.borderLight),
          bottom: BorderSide(color: AppColors.borderLight),
        ),
      ),
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _SliverTabBarDelegate oldDelegate) => false;
}
