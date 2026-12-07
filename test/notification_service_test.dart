import 'package:flutter_test/flutter_test.dart';
import 'package:tmr_properties/core/services/notification_service.dart';

void main() {
  group('NotificationService', () {
    test('uses backend-specified high-importance Android channel ID', () {
      expect(NotificationService.channelId, 'tmr_high_importance_channel');
    });

    test('extractNotificationContent prefers FCM notification fields over data', () {
      final content = NotificationService.extractNotificationContent(
        notificationTitle: 'New WhatsApp Message',
        notificationBody: 'Hello from client',
        data: {'title': 'Fallback Title', 'body': 'Fallback Body'},
      );
      expect(content.title, 'New WhatsApp Message');
      expect(content.body, 'Hello from client');
    });

    test('extractNotificationContent falls back to data payload keys for data-only FCM', () {
      final content = NotificationService.extractNotificationContent(
        data: {
          'title': 'Lead Assigned',
          'message': 'Ritas assigned to you',
          'type': 'lead_assigned',
          'lead_id': '2',
        },
      );
      expect(content.title, 'Lead Assigned');
      expect(content.body, 'Ritas assigned to you');
    });

    test('extractNotificationContent defaults empty title to TMR Properties', () {
      final content = NotificationService.extractNotificationContent(
        data: {'text': 'New enquiry'},
      );
      expect(content.title, 'TMR Properties');
      expect(content.body, 'New enquiry');
    });
  });
}
