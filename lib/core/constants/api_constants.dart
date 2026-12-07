class ApiConstants {
  static const String baseUrl = 'https://tictechnologies.in/stage/tmrrealestate/api/v1';

  // Auth
  static const String login = '/auth/login';
  static const String managerLogin = '/manager/login';
  static const String counselorLogin = '/counselor/login';
  static const String profile = '/auth/profile';
  static const String changePassword = '/auth/change-password';
  static const String saveFcmToken = '/auth/save-fcm-token';
  static const String removeFcmToken = '/auth/remove-fcm-token';

  // Attendance
  static const String attendanceStatus = '/attendance/status';
  static const String punchIn = '/attendance/punch-in';
  static const String punchOut = '/attendance/punch-out';
  static const String attendanceHistory = '/attendance/history';

  // Manager - Counselors
  static const String managerCounselors = '/manager/counselors';
  static const String presentCounselors = '/manager/counselors/present';
  static const String createCounselor = '/manager/counselors/create';
  static const String unassignedCounselors = '/manager/counselors/unassigned';
  static const String assignExistingCounselor = '/manager/counselors/assign-existing';

  // Dashboard
  static const String dashboard = '/dashboard';

  // Leads
  static const String leadsList = '/leads';
  static const String leads = '/leads'; // Alias
  static const String pendingLeads = '/leads/pending';
  static const String leadDetail = '/leads/detail'; // + /:id
  static const String assignLeads = '/leads/assign';
  static const String reassignLead = '/leads/reassign';
  static const String updateStatus = '/leads/update-status';
  static const String createLead = '/leads/create';
  static const String addCall = '/leads/add-call';
  static const String addNote = '/leads/add-note';
  static const String leadNotes = '/leads/notes'; // + /:id
  static const String addAltPhone = '/leads/add-alternate-phone';
  static const String addEvent = '/leads/add-event';
  static const String leadTimeline = '/leads/timeline'; // + /:id

  // WhatsApp Chat & Bot Management
  static const String leadChat = '/leads/chat'; // + /:id
  static const String chatsList = '/leads/chats';
  static const String unreadChats = '/leads/unread-chats';
  static const String markChatRead = '/leads/chat/mark-read';
  static const String sendChatMessage = '/leads/chat/send';
  static const String sendChatMedia = '/leads/chat/send-media';
  static const String toggleChatBot = '/leads/chat/toggle-bot';

  // Master Data
  static const String masterData = '/master/data';
}
