import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tmr_properties/core/constants/api_constants.dart';
import 'package:tmr_properties/core/services/storage_service.dart';
import 'package:tmr_properties/main.dart';
import 'package:tmr_properties/models/chat_model.dart';
import 'package:tmr_properties/models/dashboard_model.dart';
import 'package:tmr_properties/views/auth/login_screen.dart';
import 'package:tmr_properties/views/auth/splash_screen.dart';
import 'package:tmr_properties/views/widgets/brand_logo.dart';
import 'package:tmr_properties/views/widgets/empty_state.dart';

void main() {
  testWidgets('App smoke test renders SplashScreen then transitions to LoginScreen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await StorageService.init();

    await tester.pumpWidget(const TmrPropertiesApp());
    expect(find.byType(TmrPropertiesApp), findsOneWidget);
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(TmrBrandLogo), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('TMR PROPERTIES'), findsOneWidget);
  });

  test('ApiConstants uses TMR Real Estate base URL and endpoints', () {
    expect(ApiConstants.baseUrl, 'https://tictechnologies.in/stage/tmrrealestate/api/v1');
    expect(ApiConstants.leadsList, '/leads');
    expect(ApiConstants.chatsList, '/leads/chats');
    expect(ApiConstants.unreadChats, '/leads/unread-chats');
    expect(ApiConstants.markChatRead, '/leads/chat/mark-read');
    expect(ApiConstants.saveFcmToken, '/auth/save-fcm-token');
    expect(ApiConstants.removeFcmToken, '/auth/remove-fcm-token');
  });

  test('DashboardDataModel computes conversion fallback from status_breakdown', () {
    final model = DashboardDataModel.fromJson({
      'role': 'counselor_manager',
      'total_team_leads': 100,
      'total_counselors': 4,
      'unassigned_leads': 12,
      'pending_leads_count': 8,
      'today_team_calls': 36,
      'status_breakdown': [
        {'status_id': 1, 'status_name': 'Pending', 'count': 12},
        {'status_id': 55, 'status_name': 'Registration completed', 'count': 14},
      ],
    });

    expect(model.isManager, isTrue);
    expect(model.convertedLeads, 14);
    expect(model.conversionRate, '14%');
  });

  test('UnreadChatsDataModel parses unread chat leads response', () {
    final data = UnreadChatsDataModel.fromJson({
      'total_unread_leads': 1,
      'total_unread_messages': 3,
      'leads': [
        {
          'lead_id': 105,
          'lead_name': 'Kiran Kumar',
          'phone': '9847000000',
          'status_id': 49,
          'status_name': 'Intrested',
          'unread_chat_count': 3,
          'has_unread_chat': true,
          'last_unread_message': 'Can you share the villa floor plan?',
          'last_unread_type': 'text',
          'last_unread_time': '2026-12-03 16:40:15',
        },
      ],
    });

    expect(data.totalUnreadLeads, 1);
    expect(data.totalUnreadMessages, 3);
    expect(data.leads.first.leadName, 'Kiran Kumar');
    expect(data.leads.first.unreadChatCount, 3);
  });

  test('ChatInboxDataModel and ChatMessageModel parse delivery_status and documents', () {
    final inbox = ChatInboxDataModel.fromJson({
      'total_unread_leads': 1,
      'total_unread_messages': 2,
      'chats': [
        {
          'lead_id': 105,
          'lead_name': 'Kiran Kumar',
          'phone': '9847000000',
          'unread_chat_count': 2,
          'last_message': 'Sent floor plan',
          'last_message_type': 'document',
          'last_sender_type': 'agent',
          'last_message_delivery_status': 'read',
          'last_message_time': '2026-12-05 15:40:15',
        },
      ],
    });

    expect(inbox.chats.length, 1);
    expect(inbox.chats.first.isLastFromAgent, isTrue);
    expect(inbox.chats.first.lastMessageDeliveryStatus, 'read');

    final docMsg = ChatMessageModel.fromJson({
      'id': 12,
      'message': '[Document]',
      'media_url': 'https://tictechnologies.in/stage/tmrrealestate/uploads/chat_media/plan.pdf',
      'message_type': 'document',
      'file_name': 'Villa_Floor_Plan.pdf',
      'sender_type': 'agent',
      'delivery_status': 'delivered',
      'created_at': '2026-12-05 15:40:15',
    });

    expect(docMsg.isDocument, isTrue);
    expect(docMsg.displayFileName, 'Villa_Floor_Plan.pdf');
    expect(docMsg.effectiveDeliveryStatus, 'delivered');
  });

  testWidgets('EmptyState.networkError renders retry button and triggers callback',
      (WidgetTester tester) async {
    var retried = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmptyState.networkError(
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text('Connection Interrupted'), findsOneWidget);
    expect(find.text('Retry Connection'), findsOneWidget);
    await tester.tap(find.text('Retry Connection'));
    expect(retried, isTrue);
  });
}
