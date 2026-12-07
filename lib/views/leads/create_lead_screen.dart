import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconex_flutter/iconex_flutter.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/helpers.dart';
import '../../models/counselor_model.dart';
import '../../models/master_data_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/counselors_provider.dart';
import '../../providers/leads_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/empty_state.dart';

class CreateLeadScreen extends StatefulWidget {
  const CreateLeadScreen({super.key});

  @override
  State<CreateLeadScreen> createState() => _CreateLeadScreenState();
}

class _CreateLeadScreenState extends State<CreateLeadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _altPhoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _propertyController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController(text: 'Kochi');
  final _stateController = TextEditingController(text: 'Kerala');
  final _pincodeController = TextEditingController();
  final _notesController = TextEditingController();

  dynamic _selectedSourceId = 5; // Default: Manual / Direct Inquiry (5)
  dynamic _selectedCounselorId;
  bool _isSubmitting = false;

  final List<String> _popularProperties = const [
    '3 BHK Villa',
    '3 BHK Luxury Apartment',
    '2 BHK Flat',
    'Commercial Office Space',
    'Residential Plot',
    'Waterfront Apartment',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDropdowns();
      final auth = context.read<AuthProvider>();
      if (auth.isCounselor && auth.user != null) {
        setState(() {
          _selectedCounselorId = auth.user!.userId;
        });
      }
    });
  }

  Future<void> _loadDropdowns() async {
    context.read<LeadsProvider>().fetchMasterData(forceRefresh: true);
    if (context.read<AuthProvider>().isManager) {
      context.read<CounselorsProvider>().fetchPresentCounselors();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _altPhoneController.dispose();
    _emailController.dispose();
    _propertyController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final propertyVal = _propertyController.text.trim();
    final res = await context.read<LeadsProvider>().createLead(
          leadName: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          altPhone: _altPhoneController.text.trim(),
          email: _emailController.text.trim(),
          propertyRequirement: propertyVal,
          leadSource: _selectedSourceId,
          address: _addressController.text.trim(),
          city: _cityController.text.trim(),
          state: _stateController.text.trim(),
          pincode: _pincodeController.text.trim(),
          notes: _notesController.text.trim(),
          assignToCounselorId: _selectedCounselorId,
        );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res.success) {
      Helpers.showSnackBar(context, message: res.message, isSuccess: true);
      Navigator.of(context).pop();
    } else {
      Helpers.showSnackBar(context, message: res.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final leadsProv = context.watch<LeadsProvider>();
    final master = leadsProv.masterData;
    final counselorProv = context.watch<CounselorsProvider>();
    final presentCounselors = counselorProv.presentCounselors;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'Register New Property Lead',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        leading: IconButton(
          icon: Icon(Iconex.light.left, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (leadsProv.masterDataError != null && master == null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: NetworkErrorBanner(
                    message: leadsProv.masterDataError!,
                    onRetry: _loadDropdowns,
                  ),
                ),

              // Info Header Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceSecondary,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border, width: 1),
                      ),
                      child: const Icon(Icons.apartment_rounded, color: AppColors.primary, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Real Estate Client Lead',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Register prospect details into TMR Properties CRM.',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Section: Client Info
              _buildSectionTitle('Client Information'),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _nameController,
                label: 'Client Full Name *',
                hint: 'e.g. Suresh Menon',
                prefixIcon: Icon(Iconex.light.users, size: 18, color: AppColors.textSecondary),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Client name is required' : null,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _phoneController,
                      label: 'Primary Phone *',
                      hint: '9846123456',
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icon(Iconex.light.call, size: 18, color: AppColors.textSecondary),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Phone is required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomTextField(
                      controller: _altPhoneController,
                      label: 'Alternate Phone',
                      hint: '9446123456',
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icon(Iconex.light.call, size: 18, color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _emailController,
                label: 'Email Address',
                hint: 'suresh@example.com',
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icon(Iconex.light.messageSquare, size: 18, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),

              // Section: Property Requirement
              _buildSectionTitle('Property Requirement'),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _propertyController,
                label: 'Property Interested In *',
                hint: 'e.g. 3 BHK Villa / Commercial 2500 sqft',
                prefixIcon: const Icon(Icons.home_work_outlined, size: 18, color: AppColors.primary),
                onChanged: (_) => setState(() {}),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Property requirement is required' : null,
              ),
              const SizedBox(height: 8),

              // Quick Property Suggestions Chips
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: _popularProperties.map((prop) {
                  final isSelected = _propertyController.text.trim() == prop;
                  return InkWell(
                    onTap: () {
                      setState(() {
                        _propertyController.text = prop;
                      });
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      child: Text(
                        prop,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // Section: Source & Assignment
              _buildSectionTitle('Lead Source & Assignment'),
              const SizedBox(height: 12),

              Text(
                'Inquiry Source Channel',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              () {
                final sourceMap = <String, SourceMasterModel>{};
                for (final s in (master?.sources ?? [])) {
                  if (s.id.isNotEmpty) sourceMap[s.id] = s;
                }
                final sourcesList = sourceMap.values.toList();
                final hasMatch =
                    _selectedSourceId != null && sourceMap.containsKey(_selectedSourceId.toString());
                final effectiveSource = hasMatch
                    ? _selectedSourceId.toString()
                    : (sourcesList.isNotEmpty ? sourcesList.first.id : '5');

                return DropdownButtonFormField<String>(
                  key: ValueKey(effectiveSource),
                  initialValue: sourcesList.any((s) => s.id == effectiveSource) ? effectiveSource : null,
                  isExpanded: true,
                  hint: Text(
                    sourcesList.isEmpty ? 'Select source (Default: Manual)' : 'Select source channel',
                    style: GoogleFonts.plusJakartaSans(fontSize: 13),
                  ),
                  decoration: InputDecoration(
                    prefixIcon: Icon(Iconex.light.search, size: 18, color: AppColors.textSecondary),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  items: sourcesList.map((s) {
                    return DropdownMenuItem<String>(
                      value: s.id,
                      child: Text(s.leadSource, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() => _selectedSourceId = val);
                  },
                );
              }(),
              const SizedBox(height: 16),

              // Counselor Assignment (Only counselors present today)
              if (auth.isManager) ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Assign Counselor',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.successLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Punched In Today Only',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.success,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                () {
                  final counselorMap = <String, CounselorModel>{};
                  for (final c in presentCounselors) {
                    counselorMap[c.userId.toString()] = c;
                  }
                  final counselorsList = counselorMap.values.toList();
                  final hasMatch = _selectedCounselorId != null &&
                      counselorMap.containsKey(_selectedCounselorId.toString());
                  final effectiveCounselor = hasMatch ? _selectedCounselorId.toString() : null;

                  return DropdownButtonFormField<String>(
                    key: ValueKey(effectiveCounselor ?? 'none'),
                    initialValue: effectiveCounselor,
                    isExpanded: true,
                    hint: Text(
                      counselorsList.isEmpty
                          ? 'No counselors punched in today (leave unassigned)'
                          : 'Select present counselor',
                      style: GoogleFonts.plusJakartaSans(fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                    decoration: InputDecoration(
                      prefixIcon: Icon(Iconex.light.user, size: 18, color: AppColors.textSecondary),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Leave Unassigned (Pending Lead)', overflow: TextOverflow.ellipsis),
                      ),
                      ...counselorsList.map((c) {
                        return DropdownMenuItem<String>(
                          value: c.userId.toString(),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text('${c.name} (${c.phone})', overflow: TextOverflow.ellipsis),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                    onChanged: (val) {
                      setState(() => _selectedCounselorId = val);
                    },
                  );
                }(),
                const SizedBox(height: 24),
              ],

              // Section: Location & Address
              _buildSectionTitle('Location & Address'),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _addressController,
                label: 'Address / Locality',
                hint: 'e.g. Edappally / Marine Drive',
                prefixIcon: Icon(Iconex.light.location, size: 18, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      controller: _cityController,
                      label: 'City',
                      hint: 'Kochi',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomTextField(
                      controller: _stateController,
                      label: 'State',
                      hint: 'Kerala',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: CustomTextField(
                      controller: _pincodeController,
                      label: 'Pincode',
                      hint: '682001',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Section: Initial Notes & Remarks
              _buildSectionTitle('Inquiry Notes & Budget'),
              const SizedBox(height: 12),
              CustomTextField(
                controller: _notesController,
                label: 'Initial Conversation Notes',
                hint: 'e.g. Met at property expo. Budget 85-95 Lakhs, prefers Saturday site visit.',
                maxLines: 3,
                prefixIcon: const Icon(Icons.edit_note_rounded, size: 20, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 28),

              // Submit Button
              CustomButton(
                text: auth.isManager ? 'Register Property Lead' : 'Register Lead',
                isLoading: _isSubmitting,
                icon: const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 18),
                onPressed: _submit,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.2,
            ),
          ),
        ),
      ],
    );
  }
}
