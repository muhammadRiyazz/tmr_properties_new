import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconex_flutter/iconex_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../models/counselor_model.dart';
import '../../providers/counselors_provider.dart';
import 'create_counselor_screen.dart';
import '../widgets/empty_state.dart';
import '../widgets/shimmer_loading.dart';
import '../widgets/status_badge.dart';

class CounselorListScreen extends StatefulWidget {
  const CounselorListScreen({super.key});

  @override
  State<CounselorListScreen> createState() => _CounselorListScreenState();
}

class _CounselorListScreenState extends State<CounselorListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CounselorsProvider>().fetchCounselors();
    });
  }

  @override
  Widget build(BuildContext context) {
    final counselorProv = context.watch<CounselorsProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Counselor Team',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Iconex.light.loading, color: Colors.white, size: 20),
            tooltip: 'Refresh',
            onPressed: () => counselorProv.fetchCounselors(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        elevation: 2,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
        label: Text(
          'Add Counselor',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700, letterSpacing: 0.1),
        ),
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CreateCounselorScreen()),
          );
        },
      ),
      body: counselorProv.isLoading && counselorProv.counselors.isEmpty
          ? const ShimmerCounselorList(count: 5)
          : RefreshIndicator(
              onRefresh: () => counselorProv.fetchCounselors(),
              color: AppColors.primary,
              child: counselorProv.errorMessage != null && counselorProv.counselors.isEmpty
                  ? EmptyState.apiError(
                      message: counselorProv.errorMessage!,
                      isNetworkError: counselorProv.isNetworkError,
                      onRetry: () => counselorProv.fetchCounselors(),
                    )
                  : counselorProv.counselors.isEmpty
                      ? EmptyState(
                          scrollable: true,
                          iconData: Icons.groups_outlined,
                          accentColor: AppColors.accent,
                          title: 'Build Your Sales Team',
                          message:
                              'No property counselors are registered under your team yet. Onboard counselors to start assigning real estate leads.',
                          actionText: 'Register First Counselor',
                          actionIcon: Icons.person_add_alt_1_rounded,
                          onAction: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const CreateCounselorScreen()),
                            );
                          },
                        )
                      : Column(
                          children: [
                            if (counselorProv.errorMessage != null)
                              NetworkErrorBanner(
                                message: counselorProv.errorMessage!,
                                isNetworkError: counselorProv.isNetworkError,
                                onRetry: () => counselorProv.fetchCounselors(),
                              ),
                            Expanded(
                              child: ListView.separated(
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                                itemCount: counselorProv.counselors.length,
                                separatorBuilder: (context, index) => const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  final c = counselorProv.counselors[index];
                                  return _buildCounselorCard(c);
                                },
                              ),
                            ),
                          ],
                        ),
            ),
    );
  }

  Widget _buildCounselorCard(CounselorModel c) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: AppColors.surfaceSecondary,
                child: Text(
                  Helpers.getInitials(c.name),
                  style: const TextStyle(
                    color: AppColors.primary,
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
                    Text(
                      c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Emp ID: ${c.empId} • Joined: ${c.joiningDate ?? 'N/A'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge.attendance(isPresent: c.isPresent),
            ],
          ),
          const SizedBox(height: 14),

          // Contact details
          Row(
            children: [
              Flexible(
                child: InkWell(
                  onTap: () => Helpers.makePhoneCall(c.phone, context: context),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Iconex.filled.call, size: 14, color: AppColors.success),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          c.phone,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (c.email != null && c.email!.isNotEmpty) ...[
                const SizedBox(width: 14),
                Icon(Iconex.light.messageSquare, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    c.email!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),

          if (c.punchInTime != null && c.punchInTime!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Shift started at: ${c.punchInTime}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            ),
          ],

          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),

          // Performance stats
          Row(
            children: [
              Expanded(child: _buildMiniMetric('Total Leads', '${c.totalLeads}', AppColors.accent)),
              Expanded(child: _buildMiniMetric('Closed', '${c.closedLeads}', AppColors.success)),
              Expanded(child: _buildMiniMetric('Calls Today', '${c.todayCalls}', AppColors.primary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniMetric(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: color,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
