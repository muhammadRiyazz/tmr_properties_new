import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/network/exceptions.dart';
import '../models/chat_model.dart';
import '../models/lead_model.dart';
import '../services/api_service.dart';

class ChatProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  LeadChatDataModel? _chatData;
  bool _isLoading = false;
  bool _isSending = false;
  bool _isTogglingBot = false;
  bool _isPolling = false;
  String? _errorMessage;
  bool _isNetworkError = false;

  // Unread chats state
  UnreadChatsDataModel? _unreadChats;
  bool _isLoadingUnread = false;
  String? _unreadError;
  bool _isUnreadNetworkError = false;

  // Full WhatsApp-style Inbox state
  ChatInboxDataModel? _inboxData;
  bool _isLoadingInbox = false;
  String? _inboxError;
  bool _isInboxNetworkError = false;
  bool _isUsingFallbackInbox = false;

  LeadChatDataModel? get chatData => _chatData;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  bool get isTogglingBot => _isTogglingBot;
  bool get isPolling => _isPolling;
  String? get errorMessage => _errorMessage;
  bool get isNetworkError => _isNetworkError;

  UnreadChatsDataModel? get unreadChats => _unreadChats;
  bool get isLoadingUnread => _isLoadingUnread;
  String? get unreadError => _unreadError;
  bool get isUnreadNetworkError => _isUnreadNetworkError;

  ChatInboxDataModel? get inboxData => _inboxData;
  bool get isLoadingInbox => _isLoadingInbox;
  String? get inboxError => _inboxError;
  bool get isInboxNetworkError => _isInboxNetworkError;
  bool get isUsingFallbackInbox => _isUsingFallbackInbox;

  int get totalUnreadMessages =>
      _inboxData?.totalUnreadMessages ?? _unreadChats?.totalUnreadMessages ?? 0;
  int get totalUnreadLeads =>
      _inboxData?.totalUnreadLeads ?? _unreadChats?.totalUnreadLeads ?? 0;

  int get latestMessageId => _chatData?.latestMessageId ?? 0;

  /// Fetches the WhatsApp-style Chat Inbox (`GET /leads/chats`), with automatic
  /// graceful fallback to merging `/leads/unread-chats` + `/leads` if `/leads/chats`
  /// is not yet deployed on the server.
  Future<void> fetchChatsInbox({
    String? search,
    bool unreadOnly = false,
    dynamic counselorId,
  }) async {
    _isLoadingInbox = true;
    _inboxError = null;
    _isInboxNetworkError = false;
    notifyListeners();

    try {
      final res = await _apiService.getChatsInbox(
        search: search,
        unreadOnly: unreadOnly ? 1 : 0,
        counselorId: counselorId,
      );
      if (res.isSuccess && res.data != null) {
        _inboxData = res.data;
        _isUsingFallbackInbox = false;
        _isLoadingInbox = false;
        notifyListeners();
        return;
      }
      _inboxError = res.message.isNotEmpty ? res.message : 'Failed to load chats.';
    } on ApiException catch (e) {
      // If /leads/chats isn't deployed yet (404), gracefully fall back
      if (e.statusCode == 404) {
        await _fetchInboxViaFallback(search: search, unreadOnly: unreadOnly, counselorId: counselorId);
        return;
      }
      _inboxError = e.message;
      _isInboxNetworkError = e.isNetworkError;
    } catch (_) {
      _inboxError = 'Failed to load chats. Please try again.';
    } finally {
      _isLoadingInbox = false;
      notifyListeners();
    }
  }

  Future<void> _fetchInboxViaFallback({
    String? search,
    bool unreadOnly = false,
    dynamic counselorId,
  }) async {
    try {
      _isUsingFallbackInbox = true;
      final unreadRes = await _apiService.getUnreadChats(counselorId: counselorId);
      final Map<int, ChatInboxItemModel> byLeadId = {};

      if (unreadRes.isSuccess && unreadRes.data != null) {
        _unreadChats = unreadRes.data;
        for (final u in unreadRes.data!.leads) {
          byLeadId[u.leadId] = ChatInboxItemModel.fromUnreadModel(u);
        }
      }

      if (!unreadOnly) {
        final leadsRes = await _apiService.getLeads(
          search: search,
          counselorId: counselorId,
          page: 1,
          limit: 50,
        );
        if (leadsRes.isSuccess && leadsRes.data != null) {
          final leadsList = leadsRes.data!['leads'] as List<LeadItem>? ?? [];
          for (final l in leadsList) {
            if (!byLeadId.containsKey(l.leadId)) {
              byLeadId[l.leadId] = ChatInboxItemModel(
                leadId: l.leadId,
                leadName: l.leadName,
                phone: l.phone,
                statusId: l.statusId,
                statusName: l.statusName,
                propertyRequirement: l.propertyRequirement ?? l.course,
                counselorStaffId: l.counselorStaffId,
                counselorName: l.counselorName,
                unreadChatCount: l.unreadChatCount,
                lastMessage: '',
                lastMessageType: 'text',
                lastSenderType: '',
                lastMessageTime: [l.createdDate, l.createdTime]
                    .where((s) => s != null && s.trim().isNotEmpty)
                    .join(' '),
              );
            }
          }
        }
      }

      var items = byLeadId.values.toList();
      if (search != null && search.trim().isNotEmpty) {
        final q = search.trim().toLowerCase();
        items = items.where((c) {
          return c.leadName.toLowerCase().contains(q) ||
              c.phone.toLowerCase().contains(q) ||
              c.lastMessage.toLowerCase().contains(q);
        }).toList();
      }
      if (unreadOnly) {
        items = items.where((c) => c.unreadChatCount > 0).toList();
      }

      // Unread first, preserving order
      items.sort((a, b) => b.unreadChatCount.compareTo(a.unreadChatCount));

      final unreadLeadsCount = unreadRes.data?.totalUnreadLeads ??
          items.where((c) => c.unreadChatCount > 0).length;
      final unreadMsgCount = unreadRes.data?.totalUnreadMessages ??
          items.fold<int>(0, (sum, c) => sum + c.unreadChatCount);

      _inboxData = ChatInboxDataModel(
        totalUnreadLeads: unreadLeadsCount,
        totalUnreadMessages: unreadMsgCount,
        chats: items,
      );
      _inboxError = null;
    } on ApiException catch (e) {
      _inboxError = e.message;
      _isInboxNetworkError = e.isNetworkError;
    } catch (_) {
      _inboxError = 'Failed to load chats. Please try again.';
    }
  }

  Future<void> fetchUnreadChats({dynamic counselorId}) async {
    _isLoadingUnread = true;
    _unreadError = null;
    _isUnreadNetworkError = false;
    notifyListeners();

    try {
      final res = await _apiService.getUnreadChats(counselorId: counselorId);
      if (res.isSuccess && res.data != null) {
        _unreadChats = res.data;
      } else {
        _unreadError = res.message.isNotEmpty ? res.message : 'Failed to load unread chats.';
      }
    } on ApiException catch (e) {
      _unreadError = e.message;
      _isUnreadNetworkError = e.isNetworkError;
    } catch (_) {
      _unreadError = 'Failed to load unread chats. Please try again.';
    } finally {
      _isLoadingUnread = false;
      notifyListeners();
    }
  }

  void _clearLeadUnreadLocally(int leadId) {
    if (_unreadChats != null && _unreadChats!.leads.any((l) => l.leadId == leadId)) {
      final remaining = _unreadChats!.leads.where((l) => l.leadId != leadId).toList();
      final newTotalMsgs = remaining.fold<int>(0, (sum, l) => sum + l.unreadChatCount);
      _unreadChats = UnreadChatsDataModel(
        totalUnreadLeads: remaining.length,
        totalUnreadMessages: newTotalMsgs,
        leads: remaining,
      );
    }

    if (_inboxData != null && _inboxData!.chats.any((c) => c.leadId == leadId && c.unreadChatCount > 0)) {
      final updatedChats = _inboxData!.chats.map((c) {
        if (c.leadId == leadId) {
          return c.copyWith(unreadChatCount: 0);
        }
        return c;
      }).toList();
      final newUnreadLeads = updatedChats.where((c) => c.unreadChatCount > 0).length;
      final newUnreadMsgs = updatedChats.fold<int>(0, (sum, c) => sum + c.unreadChatCount);
      _inboxData = ChatInboxDataModel(
        totalUnreadLeads: newUnreadLeads,
        totalUnreadMessages: newUnreadMsgs,
        chats: updatedChats,
      );
    }
  }

  void _updateInboxPreviewLocally({
    required int leadId,
    required String messagePreview,
    required String messageType,
    required String senderType,
    String? deliveryStatus,
  }) {
    if (_inboxData == null) return;
    final nowStr = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    final existingIdx = _inboxData!.chats.indexWhere((c) => c.leadId == leadId);
    if (existingIdx == -1) return;

    final current = _inboxData!.chats[existingIdx];
    final updated = current.copyWith(
      unreadChatCount: 0,
      lastMessage: messagePreview,
      lastMessageType: messageType,
      lastSenderType: senderType,
      lastMessageDeliveryStatus: deliveryStatus ?? current.lastMessageDeliveryStatus,
      lastMessageTime: nowStr,
    );

    final reordered = List<ChatInboxItemModel>.from(_inboxData!.chats)..removeAt(existingIdx);
    reordered.insert(0, updated);

    final unreadLeads = reordered.where((c) => c.unreadChatCount > 0).length;
    final unreadMsgs = reordered.fold<int>(0, (sum, c) => sum + c.unreadChatCount);
    _inboxData = ChatInboxDataModel(
      totalUnreadLeads: unreadLeads,
      totalUnreadMessages: unreadMsgs,
      chats: reordered,
    );
  }

  Future<void> markLeadChatRead(int leadId) async {
    try {
      final res = await _apiService.markChatRead(leadId);
      if (res.isSuccess) {
        _clearLeadUnreadLocally(leadId);
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> fetchChat(int leadId) async {
    _isLoading = true;
    _errorMessage = null;
    _isNetworkError = false;
    // Clear previous chat data if switching to a different lead
    if (_chatData != null && _chatData!.leadId != leadId) {
      _chatData = null;
    }
    notifyListeners();

    try {
      final res = await _apiService.getLeadChat(leadId);
      if (res.isSuccess && res.data != null) {
        _chatData = res.data;
        _clearLeadUnreadLocally(leadId);
      } else {
        _errorMessage = res.message.isNotEmpty ? res.message : 'Failed to load chat messages.';
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _isNetworkError = e.isNetworkError;
    } catch (_) {
      _errorMessage = 'Failed to load chat messages. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Silently poll for new messages since [lastId], and apply any live
  /// `status_updates` (sent -> delivered -> read) to existing messages.
  Future<List<ChatMessageModel>> pollNewMessages(int leadId, int lastId) async {
    if (_isPolling) return [];
    _isPolling = true;

    try {
      final res = await _apiService.getLeadChat(leadId, lastId: lastId);
      if (res.isSuccess && res.data != null) {
        final incomingData = res.data!;
        final incomingMessages = incomingData.messages;
        final statusUpdates = incomingData.statusUpdates;

        final currentMessages = List<ChatMessageModel>.from(_chatData?.messages ?? []);
        bool changed = false;

        // Apply live delivery status updates to existing synced messages
        if (statusUpdates.isNotEmpty && currentMessages.isNotEmpty) {
          final statusById = {for (final s in statusUpdates) s.id: s.deliveryStatus};
          for (int i = 0; i < currentMessages.length; i++) {
            final msg = currentMessages[i];
            if (msg.id > 0 && statusById.containsKey(msg.id)) {
              final nextStatus = statusById[msg.id]!;
              if (msg.deliveryStatus != nextStatus) {
                currentMessages[i] = msg.copyWith(deliveryStatus: nextStatus);
                changed = true;
              }
            }
          }
        }

        if (incomingMessages.isEmpty) {
          if (_chatData != null && (incomingData.chatbotState != null || changed)) {
            _chatData = _chatData!.copyWith(
              messages: currentMessages,
              chatbotActive: incomingData.chatbotActive,
              chatbotState: incomingData.chatbotState ?? _chatData!.chatbotState,
              facebookLead: incomingData.facebookLead ?? _chatData!.facebookLead,
              latestMessageId: incomingData.latestMessageId > _chatData!.latestMessageId
                  ? incomingData.latestMessageId
                  : _chatData!.latestMessageId,
            );
            notifyListeners();
          }
          return [];
        }

        final existingIds = <int>{};
        for (final m in currentMessages) {
          if (m.id > 0) existingIds.add(m.id);
        }

        final List<ChatMessageModel> newUniqueMessages = [];
        int highestId = _chatData?.latestMessageId ?? lastId;

        for (final msg in incomingMessages) {
          if (msg.id > 0 && existingIds.contains(msg.id)) {
            continue;
          }
          newUniqueMessages.add(msg);
          if (msg.id > highestId) {
            highestId = msg.id;
          }
        }

        if (newUniqueMessages.isNotEmpty || changed) {
          currentMessages.addAll(newUniqueMessages);

          if (_chatData != null) {
            _chatData = _chatData!.copyWith(
              messages: currentMessages,
              latestMessageId: highestId,
              chatbotActive: incomingData.chatbotActive,
              chatbotState: incomingData.chatbotState ?? _chatData!.chatbotState,
              facebookLead: incomingData.facebookLead ?? _chatData!.facebookLead,
            );
          } else {
            _chatData = incomingData.copyWith(
              messages: currentMessages,
              latestMessageId: highestId,
            );
          }

          if (newUniqueMessages.isNotEmpty) {
            final lastNew = newUniqueMessages.last;
            _updateInboxPreviewLocally(
              leadId: leadId,
              messagePreview: lastNew.message.isNotEmpty
                  ? lastNew.message
                  : (lastNew.isImage
                      ? '[Photo]'
                      : lastNew.isAudio
                          ? '[Voice Note]'
                          : '[Document]'),
              messageType: lastNew.messageType,
              senderType: lastNew.senderType,
              deliveryStatus: lastNew.deliveryStatus,
            );
          }

          notifyListeners();
        }

        return newUniqueMessages;
      }
      return [];
    } catch (_) {
      return [];
    } finally {
      _isPolling = false;
    }
  }

  /// Optimistically appends message with `sending` (clock) state immediately,
  /// then syncs with server or marks `failed` for retry.
  Future<({bool success, String message, String? whatsappWarning})> sendMessage(
    int leadId,
    String message, {
    String? senderName,
  }) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) {
      return (success: false, message: 'Message cannot be empty.', whatsappWarning: null);
    }

    final localId = 'local_${DateTime.now().microsecondsSinceEpoch}';
    final nowStr = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    final pendingMsg = ChatMessageModel(
      id: -1,
      localId: localId,
      userId: leadId,
      message: trimmed,
      sender: 'agent',
      senderType: 'agent',
      senderName: senderName ?? 'You',
      createdAt: nowStr,
      messageType: 'text',
      localState: 'sending',
    );

    _appendLocalMessage(leadId, pendingMsg);
    _isSending = true;
    notifyListeners();

    try {
      final res = await _apiService.sendChatMessage(
        leadId: leadId,
        message: trimmed,
      );
      _isSending = false;

      if (res.isSuccess) {
        final warning = _extractWhatsappWarning(res.data);
        _replaceOrSyncLocalMessage(
          leadId: leadId,
          localId: localId,
          responseData: res.data,
          fallbackStatus: warning != null ? 'failed' : 'sent',
        );
        _updateInboxPreviewLocally(
          leadId: leadId,
          messagePreview: trimmed,
          messageType: 'text',
          senderType: 'agent',
          deliveryStatus: warning != null ? 'failed' : 'sent',
        );
        notifyListeners();
        return (
          success: true,
          message: res.message.isNotEmpty ? res.message : 'Message sent.',
          whatsappWarning: warning,
        );
      }

      _markLocalMessageFailed(localId);
      notifyListeners();
      return (
        success: false,
        message: res.message.isNotEmpty ? res.message : 'Failed to send WhatsApp message.',
        whatsappWarning: null,
      );
    } on ApiException catch (e) {
      _isSending = false;
      _markLocalMessageFailed(localId);
      notifyListeners();
      return (success: false, message: e.message, whatsappWarning: null);
    } catch (_) {
      _isSending = false;
      _markLocalMessageFailed(localId);
      notifyListeners();
      return (
        success: false,
        message: 'Failed to dispatch WhatsApp message.',
        whatsappWarning: null,
      );
    }
  }

  /// Optimistically appends media (`image`, `audio`, or `document`) with clock icon,
  /// then uploads via `send-media`.
  Future<({bool success, String message, String? whatsappWarning})> sendMedia({
    required int leadId,
    required String mediaType, // 'image', 'audio', or 'document'
    required String filePath,
    String? caption,
    String? fileName,
    String? senderName,
  }) async {
    final localId = 'local_${DateTime.now().microsecondsSinceEpoch}';
    final nowStr = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    final resolvedName = fileName ?? filePath.split('/').last;
    final defaultPreview = mediaType == 'image'
        ? (caption?.isNotEmpty == true ? caption! : '[Photo]')
        : (mediaType == 'audio' || mediaType == 'voice'
            ? '[Voice Note]'
            : (caption?.isNotEmpty == true ? caption! : resolvedName));

    final pendingMsg = ChatMessageModel(
      id: -1,
      localId: localId,
      userId: leadId,
      message: defaultPreview,
      sender: 'agent',
      senderType: 'agent',
      senderName: senderName ?? 'You',
      createdAt: nowStr,
      messageType: mediaType,
      mediaUrl: filePath,
      caption: caption,
      fileName: resolvedName,
      localState: 'sending',
      localFilePath: filePath,
    );

    _appendLocalMessage(leadId, pendingMsg);
    _isSending = true;
    notifyListeners();

    try {
      final res = await _apiService.sendChatMedia(
        leadId: leadId,
        mediaType: mediaType,
        filePath: filePath,
        caption: caption,
      );
      _isSending = false;

      if (res.isSuccess) {
        final warning = _extractWhatsappWarning(res.data);
        _replaceOrSyncLocalMessage(
          leadId: leadId,
          localId: localId,
          responseData: res.data,
          fallbackStatus: warning != null ? 'failed' : 'sent',
        );
        _updateInboxPreviewLocally(
          leadId: leadId,
          messagePreview: defaultPreview,
          messageType: mediaType,
          senderType: 'agent',
          deliveryStatus: warning != null ? 'failed' : 'sent',
        );
        notifyListeners();
        return (
          success: true,
          message: res.message.isNotEmpty ? res.message : 'Media sent successfully.',
          whatsappWarning: warning,
        );
      }

      _markLocalMessageFailed(localId);
      notifyListeners();
      return (
        success: false,
        message: res.message.isNotEmpty ? res.message : 'Failed to send WhatsApp media.',
        whatsappWarning: null,
      );
    } on ApiException catch (e) {
      _isSending = false;
      _markLocalMessageFailed(localId);
      notifyListeners();
      return (success: false, message: e.message, whatsappWarning: null);
    } catch (_) {
      _isSending = false;
      _markLocalMessageFailed(localId);
      notifyListeners();
      return (success: false, message: 'Failed to send WhatsApp media.', whatsappWarning: null);
    }
  }

  /// Retries a failed optimistic message or media bubble in place.
  Future<({bool success, String message, String? whatsappWarning})> retryFailedMessage(
    int leadId,
    ChatMessageModel failedMsg,
  ) async {
    if (failedMsg.localId == null) {
      return (success: false, message: 'Unable to retry this message.', whatsappWarning: null);
    }

    _removeLocalMessage(failedMsg.localId!);

    if (failedMsg.messageType == 'text') {
      return sendMessage(
        leadId,
        failedMsg.message,
        senderName: failedMsg.senderName,
      );
    } else if (failedMsg.localFilePath != null && failedMsg.localFilePath!.isNotEmpty) {
      return sendMedia(
        leadId: leadId,
        mediaType: failedMsg.messageType,
        filePath: failedMsg.localFilePath!,
        caption: failedMsg.caption,
        fileName: failedMsg.fileName,
        senderName: failedMsg.senderName,
      );
    }

    return (
      success: false,
      message: 'Original attachment could not be found.',
      whatsappWarning: null,
    );
  }

  String? _extractWhatsappWarning(dynamic data) {
    if (data is! Map) return null;
    final sentFlag = data['whatsapp_sent'];
    if (sentFlag == false || sentFlag == 0 || sentFlag == '0') {
      final err = data['whatsapp_error']?.toString().trim();
      if (err != null && err.isNotEmpty) return err;
      return 'Saved in CRM, but WhatsApp delivery failed (check 24h Meta window).';
    }
    return null;
  }

  void _appendLocalMessage(int leadId, ChatMessageModel msg) {
    if (_chatData == null) {
      _chatData = LeadChatDataModel(
        leadId: leadId,
        leadName: '',
        phone: '',
        messages: [msg],
      );
    } else {
      final updated = List<ChatMessageModel>.from(_chatData!.messages)..add(msg);
      _chatData = _chatData!.copyWith(messages: updated);
    }
  }

  void _markLocalMessageFailed(String localId) {
    if (_chatData == null) return;
    final updated = _chatData!.messages.map((m) {
      if (m.localId == localId) {
        return m.copyWith(localState: 'failed', deliveryStatus: 'failed');
      }
      return m;
    }).toList();
    _chatData = _chatData!.copyWith(messages: updated);
  }

  void _removeLocalMessage(String localId) {
    if (_chatData == null) return;
    final updated = _chatData!.messages.where((m) => m.localId != localId).toList();
    _chatData = _chatData!.copyWith(messages: updated);
    notifyListeners();
  }

  void _replaceOrSyncLocalMessage({
    required int leadId,
    required String localId,
    required dynamic responseData,
    required String fallbackStatus,
  }) {
    if (_chatData == null) return;

    ChatMessageModel? parsedServerMsg;
    if (responseData is Map && responseData['chat_message'] is Map) {
      final map = Map<String, dynamic>.from(responseData['chat_message'] as Map);
      parsedServerMsg = ChatMessageModel.fromJson(map);
    }

    final updated = <ChatMessageModel>[];
    int highestId = _chatData!.latestMessageId;

    for (final m in _chatData!.messages) {
      if (m.localId == localId) {
        if (parsedServerMsg != null && parsedServerMsg.id > 0) {
          final synced = parsedServerMsg.copyWith(
            deliveryStatus: parsedServerMsg.deliveryStatus ?? fallbackStatus,
            localState: 'synced',
            fileName: parsedServerMsg.fileName ?? m.fileName,
          );
          // Avoid duplicate if poll already added this server ID
          if (!_chatData!.messages.any((existing) => existing.id == synced.id)) {
            updated.add(synced);
          }
          if (synced.id > highestId) highestId = synced.id;
        } else {
          updated.add(m.copyWith(
            localState: 'synced',
            deliveryStatus: fallbackStatus,
          ));
        }
      } else {
        updated.add(m);
      }
    }

    _chatData = _chatData!.copyWith(
      messages: updated,
      latestMessageId: highestId,
    );

    // Also poll in background to ensure server latestMessageId & bot state (step 99) are in sync
    if (parsedServerMsg == null) {
      final currentLatest = highestId;
      if (currentLatest > 0) {
        pollNewMessages(leadId, currentLatest);
      } else {
        fetchChat(leadId);
      }
    }
  }

  Future<({bool success, String message})> toggleBot(int leadId, [dynamic actionOrEnabled]) async {
    _isTogglingBot = true;
    notifyListeners();

    bool? enabled;
    String? action;
    if (actionOrEnabled is bool) {
      enabled = actionOrEnabled;
    } else if (actionOrEnabled is String) {
      action = actionOrEnabled;
      enabled = action.toLowerCase() != 'pause';
    }

    try {
      final res = await _apiService.toggleChatBot(
        leadId: leadId,
        enabled: enabled,
        action: action,
      );
      _isTogglingBot = false;
      if (res.isSuccess) {
        await fetchChat(leadId);
        return (
          success: true,
          message: res.message.isNotEmpty
              ? res.message
              : (action == 'pause' ? 'Chatbot paused. Handed over to agent.' : 'Chatbot resumed.'),
        );
      }
      notifyListeners();
      return (
        success: false,
        message: res.message.isNotEmpty ? res.message : 'Failed to update chatbot state.',
      );
    } on ApiException catch (e) {
      _isTogglingBot = false;
      notifyListeners();
      return (success: false, message: e.message);
    } catch (_) {
      _isTogglingBot = false;
      notifyListeners();
      return (success: false, message: 'Failed to update chatbot state.');
    }
  }
}
