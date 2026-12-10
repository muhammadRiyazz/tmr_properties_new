import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/notification_service.dart';
import '../../core/utils/helpers.dart';
import '../../models/chat_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/shimmer_loading.dart';
import 'full_screen_image_viewer.dart';
import 'image_preview_confirm_screen.dart';
import 'voice_player_widget.dart';

class LeadChatScreen extends StatefulWidget {
  final int leadId;
  final String leadName;
  final String phone;

  const LeadChatScreen({
    super.key,
    required this.leadId,
    required this.leadName,
    required this.phone,
  });

  @override
  State<LeadChatScreen> createState() => _LeadChatScreenState();
}

class _LeadChatScreenState extends State<LeadChatScreen> with WidgetsBindingObserver {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();
  final AudioRecorder _audioRecorder = AudioRecorder();

  Timer? _realtimeTimer;
  int _latestMessageId = 0;
  bool _isScreenActive = true;

  // Voice recording state
  bool _isRecording = false;
  DateTime? _recordStartTime;
  Timer? _recordDurationTimer;
  String _recordingDurationText = '00:00';
  String? _recordedAudioPath;

  @override
  void initState() {
    super.initState();
    NotificationService.instance.activeChatLeadId = widget.leadId;
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadInitialChat();
      _startPollingTimer();
    });
  }

  @override
  void dispose() {
    if (NotificationService.instance.activeChatLeadId == widget.leadId) {
      NotificationService.instance.activeChatLeadId = null;
    }
    WidgetsBinding.instance.removeObserver(this);
    _stopPollingTimer();
    _recordDurationTimer?.cancel();
    _audioRecorder.dispose();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _isScreenActive = true;
      NotificationService.instance.activeChatLeadId = widget.leadId;
      _pollIncomingMessages();
      _startPollingTimer();
    } else if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _isScreenActive = false;
      if (NotificationService.instance.activeChatLeadId == widget.leadId) {
        NotificationService.instance.activeChatLeadId = null;
      }
      _stopPollingTimer();
    }
  }

  void _startPollingTimer() {
    _stopPollingTimer();
    if (!_isScreenActive) return;

    _realtimeTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _pollIncomingMessages();
    });
  }

  void _stopPollingTimer() {
    _realtimeTimer?.cancel();
    _realtimeTimer = null;
  }

  Future<void> _loadInitialChat() async {
    if (!mounted) return;
    final chatProv = context.read<ChatProvider>();
    await chatProv.fetchChat(widget.leadId);
    if (!mounted) return;
    _latestMessageId = chatProv.latestMessageId;
    _scrollToBottom(jump: true);
  }

  Future<void> _pollIncomingMessages() async {
    if (!mounted || !_isScreenActive) return;
    final chatProv = context.read<ChatProvider>();
    if (chatProv.isLoading) return;

    try {
      final currentLastId = _latestMessageId > 0 ? _latestMessageId : chatProv.latestMessageId;
      final newMessages = await chatProv.pollNewMessages(widget.leadId, currentLastId);

      if (newMessages.isNotEmpty && mounted) {
        for (final m in newMessages) {
          if (m.id > _latestMessageId) {
            _latestMessageId = m.id;
          }
        }
        _scrollToBottom();
      }
    } catch (_) {}
  }

  void _scrollToBottom({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        final target = _scrollController.position.maxScrollExtent;
        if (jump) {
          _scrollController.jumpTo(target);
        } else {
          _scrollController.animateTo(
            target,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut,
          );
        }
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final senderName = context.read<AuthProvider>().user?.fullName;
    _messageController.clear();
    _scrollToBottom();

    final res = await context.read<ChatProvider>().sendMessage(
          widget.leadId,
          text,
          senderName: senderName,
        );
    if (!mounted) return;

    if (res.success) {
      _latestMessageId = context.read<ChatProvider>().latestMessageId;
      _scrollToBottom();
      if (res.whatsappWarning != null && res.whatsappWarning!.isNotEmpty) {
        Helpers.showSnackBar(context, message: res.whatsappWarning!, isWarning: true);
      }
    } else {
      Helpers.showSnackBar(context, message: res.message, isError: true);
    }
  }

  Future<void> _pickAndSendImage({required ImageSource source}) async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (image == null || !mounted) return;

      final result = await Navigator.of(context).push<Map<String, dynamic>>(
        MaterialPageRoute(
          builder: (_) => ImagePreviewConfirmScreen(
            imagePath: image.path,
            leadName: widget.leadName,
          ),
        ),
      );

      if (result == null || result['confirmed'] != true || !mounted) return;

      final caption = result['caption']?.toString();
      final senderName = context.read<AuthProvider>().user?.fullName;
      _scrollToBottom();

      final res = await context.read<ChatProvider>().sendMedia(
            leadId: widget.leadId,
            mediaType: 'image',
            filePath: image.path,
            caption: caption,
            senderName: senderName,
          );

      if (!mounted) return;
      if (res.success) {
        _latestMessageId = context.read<ChatProvider>().latestMessageId;
        _scrollToBottom();
        if (res.whatsappWarning != null && res.whatsappWarning!.isNotEmpty) {
          Helpers.showSnackBar(context, message: res.whatsappWarning!, isWarning: true);
        }
      } else {
        Helpers.showSnackBar(context, message: res.message, isError: true);
      }
    } catch (_) {
      if (mounted) {
        Helpers.showSnackBar(context, message: 'Could not access or send image.', isError: true);
      }
    }
  }

  Future<void> _pickAndSendDocument() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx'],
      );
      if (files.isEmpty || !mounted) return;
      final picked = files.first;
      final path = picked.path;
      if (path == null || path.isEmpty) {
        Helpers.showSnackBar(context, message: 'Could not read selected file.', isError: true);
        return;
      }

      final senderName = context.read<AuthProvider>().user?.fullName;
      _scrollToBottom();

      final res = await context.read<ChatProvider>().sendMedia(
            leadId: widget.leadId,
            mediaType: 'document',
            filePath: path,
            fileName: picked.name,
            caption: picked.name,
            senderName: senderName,
          );

      if (!mounted) return;
      if (res.success) {
        _latestMessageId = context.read<ChatProvider>().latestMessageId;
        _scrollToBottom();
        if (res.whatsappWarning != null && res.whatsappWarning!.isNotEmpty) {
          Helpers.showSnackBar(context, message: res.whatsappWarning!, isWarning: true);
        }
      } else {
        Helpers.showSnackBar(context, message: res.message, isError: true);
      }
    } catch (_) {
      if (mounted) {
        Helpers.showSnackBar(context, message: 'Could not select or send document.', isError: true);
      }
    }
  }

  void _showMediaPickerOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Share on WhatsApp',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildMediaOptionItem(
                      icon: Icons.photo_library_rounded,
                      label: 'Gallery',
                      color: const Color(0xFF9C27B0),
                      onTap: () {
                        Navigator.pop(ctx);
                        _pickAndSendImage(source: ImageSource.gallery);
                      },
                    ),
                    _buildMediaOptionItem(
                      icon: Icons.camera_alt_rounded,
                      label: 'Camera',
                      color: const Color(0xFFE91E63),
                      onTap: () {
                        Navigator.pop(ctx);
                        _pickAndSendImage(source: ImageSource.camera);
                      },
                    ),
                    _buildMediaOptionItem(
                      icon: Icons.picture_as_pdf_rounded,
                      label: 'PDF / Doc',
                      color: const Color(0xFF2563EB),
                      onTap: () {
                        Navigator.pop(ctx);
                        _pickAndSendDocument();
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMediaOptionItem({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withAlpha(28),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startVoiceRecording() async {
    try {
      final hasPerm = await _audioRecorder.hasPermission();
      if (!hasPerm) {
        if (mounted) {
          Helpers.showSnackBar(
            context,
            message: 'Microphone permission is required to record voice notes.',
            isError: true,
          );
        }
        return;
      }

      final tempDir = await getTemporaryDirectory();
      final path = '${tempDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      _recordedAudioPath = path;

      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000),
        path: path,
      );

      _recordStartTime = DateTime.now();
      _recordDurationTimer?.cancel();
      _recordDurationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_recordStartTime != null && mounted) {
          final diff = DateTime.now().difference(_recordStartTime!);
          final m = diff.inMinutes.remainder(60).toString().padLeft(2, '0');
          final s = diff.inSeconds.remainder(60).toString().padLeft(2, '0');
          setState(() => _recordingDurationText = '$m:$s');
        }
      });

      if (mounted) {
        setState(() {
          _isRecording = true;
          _recordingDurationText = '00:00';
        });
      }
    } catch (e) {
      if (mounted) {
        Helpers.showSnackBar(context, message: 'Failed to access microphone.', isError: true);
      }
    }
  }

  Future<void> _cancelVoiceRecording() async {
    _recordDurationTimer?.cancel();
    try {
      await _audioRecorder.stop();
    } catch (_) {}
    setState(() {
      _isRecording = false;
      _recordedAudioPath = null;
      _recordingDurationText = '00:00';
    });
  }

  Future<void> _stopAndSendVoiceNote() async {
    _recordDurationTimer?.cancel();
    try {
      final path = await _audioRecorder.stop();
      final audioPath = path ?? _recordedAudioPath;

      setState(() {
        _isRecording = false;
        _recordingDurationText = '00:00';
      });

      if (audioPath == null || audioPath.isEmpty || !mounted) return;
      final senderName = context.read<AuthProvider>().user?.fullName;
      _scrollToBottom();

      final res = await context.read<ChatProvider>().sendMedia(
            leadId: widget.leadId,
            mediaType: 'audio',
            filePath: audioPath,
            senderName: senderName,
          );

      if (!mounted) return;
      if (res.success) {
        _latestMessageId = context.read<ChatProvider>().latestMessageId;
        _scrollToBottom();
        if (res.whatsappWarning != null && res.whatsappWarning!.isNotEmpty) {
          Helpers.showSnackBar(context, message: res.whatsappWarning!, isWarning: true);
        }
      } else {
        Helpers.showSnackBar(context, message: res.message, isError: true);
      }
    } catch (_) {
      setState(() => _isRecording = false);
      if (mounted) {
        Helpers.showSnackBar(context, message: 'Could not record voice note.', isError: true);
      }
    }
  }

  Future<void> _openDocumentUrl(String pathOrUrl) async {
    final trimmed = pathOrUrl.trim();
    if (trimmed.isEmpty) return;

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      final uri = Uri.tryParse(trimmed);
      if (uri != null && await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }
    }
    if (mounted) {
      Helpers.showSnackBar(
        context,
        message: 'Document preview is available once uploaded.',
        isError: true,
      );
    }
  }

  String _extractDateKey(String createdAt) {
    final match = RegExp(r'^(\d{4}-\d{2}-\d{2})').firstMatch(createdAt.trim());
    return match?.group(1) ?? '';
  }

  String _formatDateChipLabel(String dateKey) {
    if (dateKey.isEmpty) return '';
    try {
      final dt = DateTime.parse(dateKey);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final target = DateTime(dt.year, dt.month, dt.day);
      final diff = today.difference(target).inDays;
      if (diff == 0) return 'Today';
      if (diff == 1) return 'Yesterday';
      return DateFormat('dd MMM yyyy').format(dt);
    } catch (_) {
      return dateKey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatProv = context.watch<ChatProvider>();
    final chatData = chatProv.chatData;
    final messages = chatData?.messages ?? const <ChatMessageModel>[];

    return Scaffold(
      backgroundColor: AppColors.whatsappChatBg,
      appBar: AppBar(
        backgroundColor: AppColors.whatsappDark,
        elevation: 1,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withAlpha(40),
              child: Text(
                Helpers.getInitials(widget.leadName),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.leadName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    widget.phone,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call_rounded, color: Colors.white, size: 20),
            onPressed: () => Helpers.makePhoneCall(
              widget.phone,
              context: context,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 20),
            onPressed: _loadInitialChat,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Ad Campaign Banner (when lead came from Meta Ads)
          if (chatData?.facebookLead?.campaignName != null &&
              chatData!.facebookLead!.campaignName!.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.campaign_rounded, size: 16, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ad: ${chatData.facebookLead!.campaignName ?? ''} • ${chatData.facebookLead!.adName ?? ''}',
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

          if (chatProv.errorMessage != null && chatData != null)
            NetworkErrorBanner(
              message: chatProv.errorMessage!,
              isNetworkError: chatProv.isNetworkError,
              onRetry: _loadInitialChat,
            ),

          // Message Thread
          Expanded(
            child: chatProv.isLoading && chatData == null
                ? const ShimmerChatThread()
                : chatProv.errorMessage != null && chatData == null
                    ? EmptyState.apiError(
                        message: chatProv.errorMessage!,
                        isNetworkError: chatProv.isNetworkError,
                        onRetry: _loadInitialChat,
                        scrollable: true,
                      )
                    : messages.isEmpty
                        ? EmptyState(
                            scrollable: true,
                            iconData: Icons.chat_bubble_outline_rounded,
                            accentColor: AppColors.whatsappDark,
                            title: 'Start WhatsApp Conversation',
                            message:
                                'Send a message, property photo, voice note, or PDF brochure to ${widget.leadName} via Meta WhatsApp API.',
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              final msg = messages[index];
                              final dateKey = _extractDateKey(msg.createdAt);
                              final prevDateKey =
                                  index > 0 ? _extractDateKey(messages[index - 1].createdAt) : '';
                              final showDateHeader = dateKey.isNotEmpty && dateKey != prevDateKey;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (showDateHeader)
                                    _buildDateSeparator(_formatDateChipLabel(dateKey)),
                                  _buildMessageBubble(msg),
                                ],
                              );
                            },
                          ),
          ),

          // Message Input Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            color: Colors.white,
            child: SafeArea(
              child: _isRecording
                  ? _buildRecordingInputBar()
                  : Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.attach_file_rounded,
                              color: AppColors.textSecondary, size: 24),
                          onPressed: _showMediaPickerOptions,
                          visualDensity: VisualDensity.compact,
                        ),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSecondary,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: TextField(
                              controller: _messageController,
                              maxLines: 4,
                              minLines: 1,
                              textCapitalization: TextCapitalization.sentences,
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14, fontWeight: FontWeight.w500),
                              decoration: InputDecoration(
                                hintText: 'Message...',
                                hintStyle: GoogleFonts.plusJakartaSans(
                                    fontSize: 13.5, color: AppColors.textTertiary),
                                contentPadding:
                                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        ListenableBuilder(
                          listenable: _messageController,
                          builder: (context, _) {
                            final hasText = _messageController.text.trim().isNotEmpty;
                            return Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.whatsappDark,
                              ),
                              child: IconButton(
                                icon: Icon(
                                  hasText ? Icons.send_rounded : Icons.mic_rounded,
                                  color: Colors.white,
                                  size: hasText ? 20 : 22,
                                ),
                                onPressed: hasText ? _sendMessage : _startVoiceRecording,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSeparator(String label) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(235),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildRecordingInputBar() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 24),
          onPressed: _cancelVoiceRecording,
        ),
        const SizedBox(width: 8),
        Container(
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            color: AppColors.danger,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Recording... $_recordingDurationText',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.danger,
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: _stopAndSendVoiceNote,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.whatsappDark,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.send_rounded, color: Colors.white, size: 16),
                const SizedBox(width: 6),
                Text(
                  'Send',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMessageBubble(ChatMessageModel msg) {
    final isAgent = msg.isAgent;
    final mediaPath = msg.mediaUrl ?? msg.localFilePath ?? '';
    final isImage = msg.isImage && mediaPath.isNotEmpty;
    final isAudio = msg.isAudio && mediaPath.isNotEmpty;
    final isDoc = msg.isDocument && mediaPath.isNotEmpty;
    final maxBubbleWidth = MediaQuery.of(context).size.width * 0.78;
    final mediaWidth = (maxBubbleWidth - 28).clamp(160.0, 230.0);

    return Align(
      alignment: isAgent ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onTap: msg.isFailed
            ? () async {
                final res =
                    await context.read<ChatProvider>().retryFailedMessage(widget.leadId, msg);
                if (!res.success && mounted) {
                  Helpers.showSnackBar(context, message: res.message, isError: true);
                }
              }
            : null,
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          constraints: BoxConstraints(maxWidth: maxBubbleWidth),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: isAgent ? AppColors.whatsappBubbleSelf : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(14),
              topRight: const Radius.circular(14),
              bottomLeft: Radius.circular(isAgent ? 14 : 4),
              bottomRight: Radius.circular(isAgent ? 4 : 14),
            ),
            border: msg.isFailed
                ? Border.all(color: AppColors.danger.withAlpha(140), width: 1)
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(8),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                msg.senderName.isNotEmpty ? msg.senderName : (isAgent ? 'Agent' : 'Prospect'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: isAgent ? AppColors.whatsappDark : AppColors.accent,
                ),
              ),
              const SizedBox(height: 4),

              if (isImage) ...[
                _buildImagePreview(msg, mediaPath, mediaWidth),
                if (msg.message.isNotEmpty &&
                    msg.message != '[Photo]' &&
                    msg.message != '[Image]') ...[
                  const SizedBox(height: 6),
                  Text(
                    msg.message,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13.5,
                      color: AppColors.textPrimary,
                      height: 1.35,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ] else if (isAudio) ...[
                VoicePlayerWidget(
                  audioUrl: mediaPath,
                  isAgent: isAgent,
                ),
              ] else if (isDoc) ...[
                _buildDocumentBubble(msg, mediaPath, isAgent),
              ] else ...[
                Text(
                  msg.message,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    color: AppColors.textPrimary,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],

              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (msg.isFailed) ...[
                    Text(
                      'Failed • Tap to retry',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.danger,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    Helpers.formatTo12Hour(msg.createdAt),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10,
                      color: AppColors.textTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (isAgent) ...[
                    const SizedBox(width: 4),
                    _buildDeliveryTick(msg),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePreview(ChatMessageModel msg, String mediaPath, double mediaWidth) {
    final isRemote = mediaPath.startsWith('http://') || mediaPath.startsWith('https://');

    return GestureDetector(
      onTap: isRemote
          ? () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => FullScreenImageViewer(
                    imageUrl: mediaPath,
                    title: msg.senderName.isNotEmpty ? msg.senderName : 'Image Preview',
                  ),
                ),
              );
            }
          : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: isRemote
                ? Hero(
                    tag: 'msg_img_${msg.id}_$mediaPath',
                    child: Image.network(
                      mediaPath,
                      width: mediaWidth,
                      fit: BoxFit.cover,
                      loadingBuilder: (ctx, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          width: mediaWidth,
                          height: 150,
                          color: AppColors.surfaceSecondary,
                          child: const Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        );
                      },
                      errorBuilder: (ctx, err, stack) {
                        return Container(
                          width: mediaWidth,
                          height: 120,
                          color: AppColors.surfaceSecondary,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.broken_image_rounded,
                                    color: AppColors.textTertiary, size: 30),
                                const SizedBox(height: 4),
                                Text(
                                  'Image unavailable',
                                  style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11, color: AppColors.textTertiary),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  )
                : Image.file(
                    File(mediaPath),
                    width: mediaWidth,
                    height: 170,
                    fit: BoxFit.cover,
                  ),
          ),
          if (msg.isSending)
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(110),
                shape: BoxShape.circle,
              ),
              child: const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDocumentBubble(ChatMessageModel msg, String mediaPath, bool isAgent) {
    final name = msg.displayFileName;
    final ext = name.contains('.') ? name.split('.').last.toUpperCase() : 'DOC';

    return InkWell(
      onTap: () => _openDocumentUrl(mediaPath),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isAgent ? Colors.white.withAlpha(180) : AppColors.surfaceSecondary,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border, width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.dangerLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.picture_as_pdf_rounded,
                color: AppColors.danger,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$ext • Tap to open',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryTick(ChatMessageModel msg) {
    switch (msg.effectiveDeliveryStatus) {
      case 'sending':
        return const Icon(Icons.access_time_rounded, size: 13, color: AppColors.textTertiary);
      case 'failed':
        return const Icon(Icons.error_outline_rounded, size: 14, color: AppColors.danger);
      case 'read':
        return const Icon(Icons.done_all_rounded, size: 14, color: Color(0xFF34B7F1));
      case 'delivered':
        return const Icon(Icons.done_all_rounded, size: 14, color: AppColors.textTertiary);
      case 'sent':
      default:
        return const Icon(Icons.check_rounded, size: 14, color: AppColors.textTertiary);
    }
  }
}
