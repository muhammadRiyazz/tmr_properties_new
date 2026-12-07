class MessageStatusUpdate {
  final int id;
  final String deliveryStatus;

  MessageStatusUpdate({required this.id, required this.deliveryStatus});

  factory MessageStatusUpdate.fromJson(Map<String, dynamic> json) {
    return MessageStatusUpdate(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      deliveryStatus: (json['delivery_status'] ?? json['status'] ?? 'sent')
          .toString()
          .toLowerCase(),
    );
  }
}

class ChatMessageModel {
  final int id;
  final String? localId;
  final dynamic userId;
  final String message;
  final String sender;
  final String senderType; // 'prospect', 'counselor', or 'agent'
  final String senderName;
  final String createdAt;
  final int isRead;
  final String messageType; // 'text', 'image', 'audio', 'voice', 'document'
  final String? mediaUrl;
  final String? caption;
  final String? fileName;
  final String? deliveryStatus; // 'sent', 'delivered', 'read', 'failed'
  final String localState; // 'synced', 'sending', 'failed'
  final String? localFilePath;

  ChatMessageModel({
    required this.id,
    this.localId,
    this.userId,
    required this.message,
    required this.sender,
    required this.senderType,
    required this.senderName,
    required this.createdAt,
    this.isRead = 1,
    this.messageType = 'text',
    this.mediaUrl,
    this.caption,
    this.fileName,
    this.deliveryStatus,
    this.localState = 'synced',
    this.localFilePath,
  });

  bool get isAgent =>
      senderType.toLowerCase() == 'counselor' ||
      senderType.toLowerCase() == 'agent';
  bool get isCounselor => isAgent;
  bool get isProspect => senderType.toLowerCase() == 'prospect';

  bool get isSending => localState == 'sending';
  bool get isFailed =>
      localState == 'failed' || deliveryStatus?.toLowerCase() == 'failed';
  bool get isLocalPending => localId != null && id <= 0;

  String get effectiveDeliveryStatus {
    if (localState == 'sending') return 'sending';
    if (localState == 'failed') return 'failed';
    final ds = deliveryStatus?.toLowerCase().trim();
    if (ds != null && ds.isNotEmpty) return ds;
    return 'sent';
  }

  bool get isImage {
    final lowerType = messageType.toLowerCase();
    if (lowerType == 'image') return true;
    final path = (mediaUrl ?? localFilePath ?? '').toLowerCase();
    return path.endsWith('.jpg') ||
        path.endsWith('.jpeg') ||
        path.endsWith('.png') ||
        path.endsWith('.webp');
  }

  bool get isAudio {
    final lowerType = messageType.toLowerCase();
    if (lowerType == 'audio' || lowerType == 'voice') return true;
    final path = (mediaUrl ?? localFilePath ?? '').toLowerCase();
    return path.endsWith('.m4a') ||
        path.endsWith('.mp3') ||
        path.endsWith('.wav') ||
        path.endsWith('.ogg') ||
        path.endsWith('.aac');
  }

  bool get isDocument {
    final lowerType = messageType.toLowerCase();
    if (lowerType == 'document' || lowerType == 'file') return true;
    final path = (mediaUrl ?? localFilePath ?? '').toLowerCase();
    return path.endsWith('.pdf') ||
        path.endsWith('.doc') ||
        path.endsWith('.docx') ||
        path.endsWith('.xls') ||
        path.endsWith('.xlsx');
  }

  String get displayFileName {
    if (fileName != null && fileName!.trim().isNotEmpty)
      return fileName!.trim();
    final src = mediaUrl ?? localFilePath ?? '';
    if (src.isNotEmpty) {
      final segment =
          Uri.tryParse(src)?.pathSegments.lastOrNull ?? src.split('/').last;
      if (segment.isNotEmpty) return segment;
    }
    return 'Document.pdf';
  }

  ChatMessageModel copyWith({
    int? id,
    String? localId,
    dynamic userId,
    String? message,
    String? sender,
    String? senderType,
    String? senderName,
    String? createdAt,
    int? isRead,
    String? messageType,
    String? mediaUrl,
    String? caption,
    String? fileName,
    String? deliveryStatus,
    String? localState,
    String? localFilePath,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      localId: localId ?? this.localId,
      userId: userId ?? this.userId,
      message: message ?? this.message,
      sender: sender ?? this.sender,
      senderType: senderType ?? this.senderType,
      senderName: senderName ?? this.senderName,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      messageType: messageType ?? this.messageType,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      caption: caption ?? this.caption,
      fileName: fileName ?? this.fileName,
      deliveryStatus: deliveryStatus ?? this.deliveryStatus,
      localState: localState ?? this.localState,
      localFilePath: localFilePath ?? this.localFilePath,
    );
  }

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    final sType = json['sender_type']?.toString().toLowerCase() ?? 'prospect';
    final rawType = json['message_type'] ?? json['type'] ?? json['media_type'];
    final rawMediaUrl =
        json['media_url'] ??
        json['file_url'] ??
        json['url'] ??
        json['attachment_url'];

    String mType = 'text';
    if (rawType != null && rawType.toString().trim().isNotEmpty) {
      mType = rawType.toString().toLowerCase();
    } else if (rawMediaUrl != null) {
      final u = rawMediaUrl.toString().toLowerCase();
      if (u.endsWith('.jpg') ||
          u.endsWith('.jpeg') ||
          u.endsWith('.png') ||
          u.endsWith('.webp')) {
        mType = 'image';
      } else if (u.endsWith('.m4a') ||
          u.endsWith('.mp3') ||
          u.endsWith('.wav') ||
          u.endsWith('.ogg') ||
          u.endsWith('.aac')) {
        mType = 'audio';
      } else if (u.endsWith('.pdf') ||
          u.endsWith('.doc') ||
          u.endsWith('.docx')) {
        mType = 'document';
      }
    }

    final rawDelivery = (json['delivery_status'] ?? json['whatsapp_status'])
        ?.toString()
        .toLowerCase();

    return ChatMessageModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      userId: json['user_id'],
      message: json['message']?.toString() ?? '',
      sender:
          json['sender']?.toString() ??
          (sType == 'prospect' ? 'Prospect' : 'Counselor'),
      senderType: sType,
      senderName:
          json['sender_name']?.toString() ??
          (sType == 'prospect' ? 'Prospect' : 'Counselor'),
      createdAt: json['created_at']?.toString() ?? '',
      isRead: json['is_read'] is int
          ? json['is_read']
          : int.tryParse(json['is_read']?.toString() ?? '1') ?? 1,
      messageType: mType,
      mediaUrl: rawMediaUrl?.toString(),
      caption: json['caption']?.toString(),
      fileName: json['file_name']?.toString(),
      deliveryStatus: rawDelivery,
      localState: 'synced',
    );
  }
}

class ChatbotStateModel {
  final int step;
  final String answers;

  ChatbotStateModel({required this.step, required this.answers});

  bool get isPaused => step == 99;

  factory ChatbotStateModel.fromJson(Map<String, dynamic> json) {
    return ChatbotStateModel(
      step: json['step'] is int
          ? json['step']
          : int.tryParse(json['step']?.toString() ?? '0') ?? 0,
      answers: json['answers']?.toString() ?? '',
    );
  }
}

class FacebookLeadModel {
  final String? campaignName;
  final String? adName;

  FacebookLeadModel({this.campaignName, this.adName});

  factory FacebookLeadModel.fromJson(Map<String, dynamic> json) {
    return FacebookLeadModel(
      campaignName: (json['campaign_name'] ?? json['meta_campaign'])
          ?.toString(),
      adName: (json['ad_name'] ?? json['meta_ad_id'])?.toString(),
    );
  }
}

class LeadChatDataModel {
  final int leadId;
  final String leadName;
  final String phone;
  final bool chatbotActive;
  final List<ChatMessageModel> messages;
  final ChatbotStateModel? chatbotState;
  final FacebookLeadModel? facebookLead;
  final int latestMessageId;
  final int newMessagesCount;
  final List<MessageStatusUpdate> statusUpdates;

  LeadChatDataModel({
    required this.leadId,
    required this.leadName,
    required this.phone,
    this.chatbotActive = false,
    required this.messages,
    this.chatbotState,
    this.facebookLead,
    this.latestMessageId = 0,
    this.newMessagesCount = 0,
    this.statusUpdates = const [],
  });

  LeadChatDataModel copyWith({
    int? leadId,
    String? leadName,
    String? phone,
    bool? chatbotActive,
    List<ChatMessageModel>? messages,
    ChatbotStateModel? chatbotState,
    FacebookLeadModel? facebookLead,
    int? latestMessageId,
    int? newMessagesCount,
    List<MessageStatusUpdate>? statusUpdates,
  }) {
    return LeadChatDataModel(
      leadId: leadId ?? this.leadId,
      leadName: leadName ?? this.leadName,
      phone: phone ?? this.phone,
      chatbotActive: chatbotActive ?? this.chatbotActive,
      messages: messages ?? this.messages,
      chatbotState: chatbotState ?? this.chatbotState,
      facebookLead: facebookLead ?? this.facebookLead,
      latestMessageId: latestMessageId ?? this.latestMessageId,
      newMessagesCount: newMessagesCount ?? this.newMessagesCount,
      statusUpdates: statusUpdates ?? this.statusUpdates,
    );
  }

  factory LeadChatDataModel.fromJson(Map<String, dynamic> json) {
    final msgList =
        (json['messages'] as List<dynamic>?)
            ?.map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    final statusUpdatesList =
        (json['status_updates'] as List<dynamic>?)
            ?.whereType<Map<String, dynamic>>()
            .map(MessageStatusUpdate.fromJson)
            .toList() ??
        [];

    final botActive =
        json['chatbot_active'] == true ||
        json['chatbot_active'] == 1 ||
        json['chatbot_active'] == '1' ||
        (json['chatbot_state'] != null && json['chatbot_state']['step'] != 99);

    int computedLatestId = 0;
    if (json['latest_message_id'] != null) {
      computedLatestId = json['latest_message_id'] is int
          ? json['latest_message_id']
          : int.tryParse(json['latest_message_id']?.toString() ?? '0') ?? 0;
    }
    if (computedLatestId == 0 && msgList.isNotEmpty) {
      for (final m in msgList) {
        if (m.id > computedLatestId) {
          computedLatestId = m.id;
        }
      }
    }

    final int newCount = json['new_messages_count'] is int
        ? json['new_messages_count']
        : int.tryParse(json['new_messages_count']?.toString() ?? '0') ?? 0;

    return LeadChatDataModel(
      leadId: json['lead_id'] is int
          ? json['lead_id']
          : int.tryParse(json['lead_id']?.toString() ?? '0') ?? 0,
      leadName: json['lead_name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      chatbotActive: botActive,
      messages: msgList,
      chatbotState:
          json['chatbot_state'] != null &&
              json['chatbot_state'] is Map<String, dynamic>
          ? ChatbotStateModel.fromJson(json['chatbot_state'])
          : null,
      facebookLead:
          json['facebook_lead'] != null &&
              json['facebook_lead'] is Map<String, dynamic>
          ? FacebookLeadModel.fromJson(json['facebook_lead'])
          : null,
      latestMessageId: computedLatestId,
      newMessagesCount: newCount,
      statusUpdates: statusUpdatesList,
    );
  }
}

class UnreadChatLeadModel {
  final int leadId;
  final String leadName;
  final String phone;
  final dynamic statusId;
  final String statusName;
  final int? counselorStaffId;
  final String? counselorName;
  final int unreadChatCount;
  final bool hasUnreadChat;
  final String lastUnreadMessage;
  final String lastUnreadType;
  final String lastUnreadTime;

  UnreadChatLeadModel({
    required this.leadId,
    required this.leadName,
    required this.phone,
    this.statusId,
    this.statusName = '',
    this.counselorStaffId,
    this.counselorName,
    this.unreadChatCount = 0,
    this.hasUnreadChat = false,
    this.lastUnreadMessage = '',
    this.lastUnreadType = 'text',
    this.lastUnreadTime = '',
  });

  factory UnreadChatLeadModel.fromJson(Map<String, dynamic> json) {
    return UnreadChatLeadModel(
      leadId: json['lead_id'] is int
          ? json['lead_id']
          : int.tryParse(json['lead_id']?.toString() ?? '0') ?? 0,
      leadName: json['lead_name']?.toString() ?? 'Unknown Lead',
      phone: json['phone']?.toString() ?? '',
      statusId: json['status_id'],
      statusName: json['status_name']?.toString() ?? '',
      counselorStaffId: json['counselor_staff_id'] != null
          ? int.tryParse(json['counselor_staff_id'].toString())
          : null,
      counselorName: json['counselor_name']?.toString(),
      unreadChatCount: json['unread_chat_count'] is int
          ? json['unread_chat_count']
          : int.tryParse(json['unread_chat_count']?.toString() ?? '0') ?? 0,
      hasUnreadChat:
          json['has_unread_chat'] == true ||
          json['has_unread_chat'] == 1 ||
          json['has_unread_chat'] == '1',
      lastUnreadMessage: json['last_unread_message']?.toString() ?? '',
      lastUnreadType: json['last_unread_type']?.toString() ?? 'text',
      lastUnreadTime: json['last_unread_time']?.toString() ?? '',
    );
  }
}

class UnreadChatsDataModel {
  final int totalUnreadLeads;
  final int totalUnreadMessages;
  final List<UnreadChatLeadModel> leads;

  UnreadChatsDataModel({
    this.totalUnreadLeads = 0,
    this.totalUnreadMessages = 0,
    this.leads = const [],
  });

  factory UnreadChatsDataModel.fromJson(Map<String, dynamic> json) {
    final rawLeads = json['leads'] as List<dynamic>? ?? [];
    final leadsList = rawLeads
        .whereType<Map<String, dynamic>>()
        .map(UnreadChatLeadModel.fromJson)
        .toList();

    return UnreadChatsDataModel(
      totalUnreadLeads: json['total_unread_leads'] is int
          ? json['total_unread_leads']
          : int.tryParse(
                  json['total_unread_leads']?.toString() ??
                      '${leadsList.length}',
                ) ??
                leadsList.length,
      totalUnreadMessages: json['total_unread_messages'] is int
          ? json['total_unread_messages']
          : int.tryParse(json['total_unread_messages']?.toString() ?? '0') ?? 0,
      leads: leadsList,
    );
  }
}

/// Unified WhatsApp Inbox item supporting both `GET /leads/chats` and fallback sources.
class ChatInboxItemModel {
  final int leadId;
  final String leadName;
  final String phone;
  final dynamic statusId;
  final String statusName;
  final String? propertyRequirement;
  final int? counselorStaffId;
  final String? counselorName;
  final int unreadChatCount;
  final String lastMessage;
  final String lastMessageType; // 'text', 'image', 'audio', 'voice', 'document'
  final String lastSenderType; // 'prospect', 'agent', ''
  final String?
  lastMessageDeliveryStatus; // 'sent', 'delivered', 'read', 'failed'
  final String lastMessageTime;

  ChatInboxItemModel({
    required this.leadId,
    required this.leadName,
    required this.phone,
    this.statusId,
    this.statusName = '',
    this.propertyRequirement,
    this.counselorStaffId,
    this.counselorName,
    this.unreadChatCount = 0,
    this.lastMessage = '',
    this.lastMessageType = 'text',
    this.lastSenderType = '',
    this.lastMessageDeliveryStatus,
    this.lastMessageTime = '',
  });

  bool get hasUnread => unreadChatCount > 0;
  bool get isLastFromAgent =>
      lastSenderType.toLowerCase() == 'agent' ||
      lastSenderType.toLowerCase() == 'counselor';

  ChatInboxItemModel copyWith({
    int? unreadChatCount,
    String? lastMessage,
    String? lastMessageType,
    String? lastSenderType,
    String? lastMessageDeliveryStatus,
    String? lastMessageTime,
  }) {
    return ChatInboxItemModel(
      leadId: leadId,
      leadName: leadName,
      phone: phone,
      statusId: statusId,
      statusName: statusName,
      propertyRequirement: propertyRequirement,
      counselorStaffId: counselorStaffId,
      counselorName: counselorName,
      unreadChatCount: unreadChatCount ?? this.unreadChatCount,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageType: lastMessageType ?? this.lastMessageType,
      lastSenderType: lastSenderType ?? this.lastSenderType,
      lastMessageDeliveryStatus:
          lastMessageDeliveryStatus ?? this.lastMessageDeliveryStatus,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
    );
  }

  factory ChatInboxItemModel.fromJson(Map<String, dynamic> json) {
    final unreadCount = json['unread_chat_count'] is int
        ? json['unread_chat_count'] as int
        : int.tryParse(json['unread_chat_count']?.toString() ?? '0') ?? 0;

    return ChatInboxItemModel(
      leadId: json['lead_id'] is int
          ? json['lead_id'] as int
          : int.tryParse(json['lead_id']?.toString() ?? '0') ?? 0,
      leadName: json['lead_name']?.toString() ?? 'Unknown Lead',
      phone: json['phone']?.toString() ?? '',
      statusId: json['status_id'],
      statusName: json['status_name']?.toString() ?? '',
      propertyRequirement: json['property_requirement']?.toString(),
      counselorStaffId: json['counselor_staff_id'] != null
          ? int.tryParse(json['counselor_staff_id'].toString())
          : null,
      counselorName: json['counselor_name']?.toString(),
      unreadChatCount: unreadCount,
      lastMessage:
          (json['last_message'] ?? json['last_unread_message'])?.toString() ??
          '',
      lastMessageType:
          (json['last_message_type'] ?? json['last_unread_type'])?.toString() ??
          'text',
      lastSenderType:
          (json['last_sender_type'] ?? (unreadCount > 0 ? 'prospect' : ''))
              ?.toString() ??
          '',
      lastMessageDeliveryStatus: json['last_message_delivery_status']
          ?.toString()
          .toLowerCase(),
      lastMessageTime:
          (json['last_message_time'] ?? json['last_unread_time'])?.toString() ??
          '',
    );
  }

  factory ChatInboxItemModel.fromUnreadModel(UnreadChatLeadModel u) {
    return ChatInboxItemModel(
      leadId: u.leadId,
      leadName: u.leadName,
      phone: u.phone,
      statusId: u.statusId,
      statusName: u.statusName,
      counselorStaffId: u.counselorStaffId,
      counselorName: u.counselorName,
      unreadChatCount: u.unreadChatCount,
      lastMessage: u.lastUnreadMessage,
      lastMessageType: u.lastUnreadType,
      lastSenderType: 'prospect',
      lastMessageTime: u.lastUnreadTime,
    );
  }
}

class ChatInboxDataModel {
  final int totalUnreadLeads;
  final int totalUnreadMessages;
  final List<ChatInboxItemModel> chats;

  ChatInboxDataModel({
    this.totalUnreadLeads = 0,
    this.totalUnreadMessages = 0,
    this.chats = const [],
  });

  factory ChatInboxDataModel.fromJson(Map<String, dynamic> json) {
    final raw = (json['chats'] ?? json['leads']) as List<dynamic>? ?? [];
    final list = raw
        .whereType<Map<String, dynamic>>()
        .map(ChatInboxItemModel.fromJson)
        .toList();
    final unreadLeads = list.where((c) => c.unreadChatCount > 0).length;
    final unreadMsgs = list.fold<int>(0, (sum, c) => sum + c.unreadChatCount);

    return ChatInboxDataModel(
      totalUnreadLeads: json['total_unread_leads'] is int
          ? json['total_unread_leads'] as int
          : int.tryParse(
                  json['total_unread_leads']?.toString() ?? '$unreadLeads',
                ) ??
                unreadLeads,
      totalUnreadMessages: json['total_unread_messages'] is int
          ? json['total_unread_messages'] as int
          : int.tryParse(
                  json['total_unread_messages']?.toString() ?? '$unreadMsgs',
                ) ??
                unreadMsgs,
      chats: list,
    );
  }
}
