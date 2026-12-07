# Marc CRM - Flutter Mobile App REST API Documentation

Complete REST API specification and developer integration guide for the **Marc CRM Flutter Mobile Application** (supporting both **Counselor Manager** and **Counselor** roles).

---

## 1. General Specifications

- **Base URL:** `http://tictechnologies.in/stage/marccrm/api/v1` (Production/Staging: `https://<YOUR_CRM_DOMAIN>/api/v1`)
- **Default Data Format:** `application/json` (UTF-8)
- **Supported HTTP Methods:** `GET`, `POST`, `OPTIONS`
- **CORS:** Enabled (`*`) with pre-flight `OPTIONS` handling.

### Standard Response Format

#### Success Response
```json
{
  "status": "SUCCESS",
  "statusCode": 0,
  "message": "Descriptive success message",
  "data": { ... }
}
```

#### Error Response
```json
{
  "status": "FAILED",
  "statusCode": 1,
  "message": "Detailed error description",
  "data": null
}
```

### Standard Status Codes Table

| `statusCode` | Status String | Description |
| :--- | :--- | :--- |
| `0` | `SUCCESS` | Request was processed successfully. Payload is present in `data`. |
| `1` | `FAILED` | Business logic failure, missing fields, or validation error. |
| `401` | `FAILED` | Missing, invalid, or expired authentication token. |
| `403` | `FAILED` | Role access forbidden for this endpoint. |
| `404` | `FAILED` | Requested resource/lead/counselor not found. |

### Authentication Header
Every authenticated request must include the JWT Bearer token in the HTTP `Authorization` header:
```http
Authorization: Bearer <TOKEN>
Content-Type: application/json
```
*(Fallback: The token can also be passed in JSON body or query param as `{"token": "<TOKEN>"}`).*

---

## 2. User Roles & Permissions

| Role | `user_under` Code | Description |
| :--- | :--- | :--- |
| **Counselor Manager** | `1912` | Manages team of counselors, monitors daily attendance, assigns/reassigns leads, views aggregate metrics. |
| **Counselor** | `510` | Punches daily attendance, works assigned leads, logs calls/notes, chats via WhatsApp, updates lead statuses. |

---

## 3. Authentication & Profile Endpoints

### 3.1. Unified Login
Authenticate either a Counselor Manager or a Counselor.

- **Endpoint:** `POST /api/v1/auth/login`
- **Auth Required:** No

#### Request Body
```json
{
  "email": "counselor@marcdigitalcampus.com",
  "password": "your_secure_password"
}
```

#### Response (`200 OK`)
```json
{
  "status": "SUCCESS",
  "statusCode": 0,
  "message": "Login successful.",
  "data": {
    "token": "eyJ1aWQiOjEy...30day_signed_token",
    "user": {
      "id": 12,
      "user_id": 45,
      "username": "counselor1",
      "email": "counselor@marcdigitalcampus.com",
      "phone": "9876543210",
      "firstname": "Rahul",
      "lastname": "Kumar",
      "user_under": 510,
      "role_name": "Counselor",
      "is_manager": false,
      "is_counselor": true,
      "assigned_manager_id": 5,
      "assigned_manager_name": "Senior Manager"
    },
    "attendance_status": {
      "is_punched_in": true,
      "first_punch_in": "2026-11-20 09:30:15",
      "last_punch_out": null,
      "total_seconds": 7200,
      "formatted_work_hours": "02h 00m"
    }
  }
}
```

---

### 3.2. Role-Restricted Logins
- `POST /api/v1/manager/login`: Rejects credentials if user is not a Counselor Manager (`user_under == 1912`).
- `POST /api/v1/counselor/login`: Rejects credentials if user is not a Counselor (`user_under == 510`).

---

### 3.3. Get Profile
Fetch the latest profile and attendance status of the logged-in user.

- **Endpoint:** `GET /api/v1/auth/profile`
- **Headers:** `Authorization: Bearer <TOKEN>`

---

### 3.4. Change Password
- **Endpoint:** `POST /api/v1/auth/change-password`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Request Body
```json
{
  "old_password": "current_password",
  "new_password": "new_password_123",
  "confirm_password": "new_password_123"
}
```

---

## 4. Attendance Management Endpoints

Counselors must punch in to be marked **PRESENT**. The system restricts lead assignments only to counselors marked present.

### 4.1. Attendance Status
Get current day punch status and hours worked.

- **Endpoint:** `GET /api/v1/attendance/status`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Response (`200 OK`)
```json
{
  "status": "SUCCESS",
  "statusCode": 0,
  "message": "Attendance status fetched.",
  "data": {
    "is_punched_in": true,
    "first_punch_in": "2026-11-20 09:15:00",
    "last_punch_out": null,
    "total_seconds": 10800,
    "formatted_work_hours": "03h 00m",
    "today_punches": [
      {
        "id": 101,
        "type": "PUNCH_IN",
        "time": "09:15:00",
        "location": "Kochi Campus",
        "latitude": "9.9816",
        "longitude": "76.2999"
      }
    ]
  }
}
```

---

### 4.2. Punch In
- **Endpoint:** `POST /api/v1/attendance/punch-in`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Request Body
```json
{
  "latitude": "9.9816",
  "longitude": "76.2999",
  "location": "Marc Digital Campus, Kochi"
}
```

---

### 4.3. Punch Out
- **Endpoint:** `POST /api/v1/attendance/punch-out`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Request Body
```json
{
  "latitude": "9.9816",
  "longitude": "76.2999",
  "location": "Marc Digital Campus, Kochi"
}
```

---

### 4.4. Attendance History
Fetch monthly log of work hours and punch timings.

- **Endpoint:** `GET /api/v1/attendance/history`
- **Headers:** `Authorization: Bearer <TOKEN>`
- **Query Params:** `month` (1-12), `year` (e.g. 2026), `counselor_id` (optional, for Managers)

---

## 5. Counselor Manager Endpoints

### 5.1. List Team Counselors
Returns all counselors under the authenticated manager with attendance status and lead counts.

- **Endpoint:** `GET /api/v1/manager/counselors`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Response (`200 OK`)
```json
{
  "status": "SUCCESS",
  "statusCode": 0,
  "message": "Counselors fetched.",
  "data": [
    {
      "id": 12,
      "staff_id": 45,
      "name": "Rahul Kumar",
      "email": "rahul@marcdigitalcampus.com",
      "phone": "9876543210",
      "is_present_today": true,
      "attendance_status": "PRESENT",
      "first_punch_in": "09:15 AM",
      "last_punch_out": null,
      "total_leads_count": 48,
      "active_leads_count": 32,
      "converted_leads_count": 16
    }
  ]
}
```

---

### 5.2. List Present Counselors (For Lead Assignment Dropdown)
Fetches only counselors who are currently **PRESENT** today.

- **Endpoint:** `GET /api/v1/manager/counselors/present`
- **Headers:** `Authorization: Bearer <TOKEN>`

---

### 5.3. Create New Counselor
- **Endpoint:** `POST /api/v1/manager/counselors/create`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Request Body
```json
{
  "firstname": "Anjali",
  "lastname": "Nair",
  "email": "anjali@marcdigitalcampus.com",
  "phone": "9847123456",
  "password": "Password@123",
  "gender": "2"
}
```

---

### 5.4. Unassigned Counselors & Assign Existing
- `GET /api/v1/manager/counselors/unassigned`: Lists counselors not yet mapped to any manager.
- `POST /api/v1/manager/counselors/assign-existing`: Body: `{"counselor_ids": [12, 14]}`.

---

## 6. Dashboard Endpoints

### 6.1. Role-Based Dashboard Metrics
Returns statistics and performance metrics according to the user's role.

- **Endpoint:** `GET /api/v1/dashboard`
- **Headers:** `Authorization: Bearer <TOKEN>`
- **Optional Query Params:** `date_from`, `date_to`, `counselor_id`

#### Response (`200 OK`)
```json
{
  "status": "SUCCESS",
  "statusCode": 0,
  "message": "Dashboard data loaded.",
  "data": {
    "role": "Counselor Manager",
    "metrics": {
      "total_leads": 284,
      "pending_unassigned_leads": 18,
      "assigned_leads": 266,
      "converted_leads": 42,
      "closed_lost_leads": 19,
      "followups_today": 12,
      "conversion_rate": "15.8%"
    },
    "status_breakdown": [
      { "status_id": 1, "status_name": "Pending", "count": 18 },
      { "status_id": 2, "status_name": "Assigned", "count": 64 },
      { "status_id": 3, "status_name": "Call Back / Followup", "count": 85 },
      { "status_id": 4, "status_name": "Admitted / Converted", "count": 42 }
    ],
    "recent_leads": [ ... ]
  }
}
```

---

## 7. Lead Management Endpoints

### 7.1. List Leads (With Filters & Pagination)
- **Endpoint:** `GET /api/v1/leads/list` (or `POST /api/v1/leads/list`)
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Request Parameters (Query or JSON Body)
| Parameter | Type | Required | Description |
| :--- | :--- | :--- | :--- |
| `page` | `int` | No | Page number (default: `1`) |
| `limit` | `int` / `string`| No | Records per page (default: `20`, or `"all"`) |
| `status_id` | `int` | No | Filter by CRM status ID |
| `counselor_id`| `int` | No | Filter by assigned counselor (Manager only) |
| `search` | `string` | No | Search across Lead Name, Phone, Course |
| `date_from` | `string` | No | Format: `YYYY-MM-DD` |
| `date_to` | `string` | No | Format: `YYYY-MM-DD` |
| `unassigned`| `int` | No | Set `1` to fetch only unassigned leads |

#### Response (`200 OK`)
```json
{
  "status": "SUCCESS",
  "statusCode": 0,
  "message": "Leads fetched successfully.",
  "data": {
    "leads": [
      {
        "id": 1065,
        "lead_name": "Sreejith",
        "phone": "919072442243",
        "alt_phone": "",
        "email": "sreejith@example.com",
        "course": "AI Integrated Digital Marketing",
        "property_requirement": "AI Integrated Digital Marketing",
        "lead_source_id": 1,
        "lead_source_name": "Meta WhatsApp Ads",
        "lead_status_id": 2,
        "lead_status_name": "Assigned",
        "assigned_counselor_id": 12,
        "assigned_counselor_name": "Rahul Kumar",
        "created_date": "2026-11-20",
        "created_time": "10:15:00 am"
      }
    ],
    "pagination": {
      "current_page": 1,
      "limit": 20,
      "total_records": 185,
      "total_pages": 10
    }
  }
}
```

---

### 7.2. Pending Leads
Quickly fetch unassigned leads awaiting counselor assignment.

- **Endpoint:** `GET /api/v1/leads/pending`
- **Headers:** `Authorization: Bearer <TOKEN>`

---

### 7.3. Lead Detail
Get the 360-degree profile of a single lead (calls, notes, WhatsApp chat status, timeline).

- **Endpoint:** `GET /api/v1/leads/detail/{lead_id}`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Response (`200 OK`)
```json
{
  "status": "SUCCESS",
  "statusCode": 0,
  "message": "Lead details loaded.",
  "data": {
    "lead": {
      "id": 1065,
      "lead_name": "Sreejith",
      "phone": "919072442243",
      "email": "",
      "course": "AI Integrated Digital Marketing",
      "lead_status": "Assigned",
      "meta_campaign": "Digital Marketing Batch Nov",
      "meta_ad_id": "120251734381580676",
      "meta_platform": "Facebook"
    },
    "assigned_counselor": {
      "id": 12,
      "name": "Rahul Kumar",
      "phone": "9876543210"
    },
    "recent_calls": [
      {
        "id": 84,
        "duration": "02m 15s",
        "status": "Connected",
        "description": "Discussed weekend batch timing",
        "date": "2026-11-20 11:30 am",
        "recording_url": "https://.../audio.mp3"
      }
    ],
    "notes": [
      {
        "id": 52,
        "note": "Candidate requested syllabus on WhatsApp",
        "created_by": "Rahul Kumar",
        "created_at": "2026-11-20 11:35 am"
      }
    ],
    "events": [
      {
        "id": 14,
        "title": "Campus Visit",
        "date": "2026-11-22 10:00:00",
        "status": "Pending"
      }
    ]
  }
}
```

---

### 7.4. Assign Leads (Single or Bulk)
Assign one or more leads to a counselor.
> [!IMPORTANT]
> The selected counselor **must be marked PRESENT today** (punched in). The API will reject assignments with code `400` if the counselor is absent.

- **Endpoint:** `POST /api/v1/leads/assign`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Request Body
```json
{
  "lead_ids": [1064, 1065],
  "counselor_id": 12
}
```

---

### 7.5. Reassign Lead
Reassign an already assigned lead to another counselor.

- **Endpoint:** `POST /api/v1/leads/reassign`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Request Body
```json
{
  "lead_id": 1065,
  "counselor_id": 15,
  "reason": "Counselor Rahul is on half-day leave"
}
```

---

### 7.6. Update Lead Status
Change the status of a lead (e.g. Connected, Not Interested, Converted, Call Back).

- **Endpoint:** `POST /api/v1/leads/update-status`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Request Body
```json
{
  "lead_id": 1065,
  "status_id": 3,
  "description": "Student will visit campus on Monday with parents"
}
```

---

### 7.7. Add Manual Lead
Create a new lead from the mobile app with immediate counselor assignment.

- **Endpoint:** `POST /api/v1/leads/create`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Request Body
```json
{
  "lead_name": "Aiswarya Menon",
  "phone": "9846112233",
  "email": "aiswarya@gmail.com",
  "alt_phone": "9447001122",
  "course": "AI Integrated HRM",
  "lead_source": 5,
  "address": "Kaloor",
  "city": "Kochi",
  "state": "Kerala",
  "pincode": "682017",
  "notes": "Walk-in inquiry at front office",
  "assign_to_counselor_id": 12
}
```

---

### 7.8. Add Call Log & Audio Recording
Log a completed telephonic call with duration and status.

- **Endpoint:** `POST /api/v1/leads/add-call`
- **Headers:** `Authorization: Bearer <TOKEN>`
- **Content-Type:** `multipart/form-data` or `application/json`

#### Request Fields
| Field | Type | Required | Description |
| :--- | :--- | :--- | :--- |
| `lead_id` | `int` | Yes | Target lead ID |
| `call_duration` | `int` | Yes | Call duration in seconds (e.g. `145`) |
| `call_status_id`| `int` | Yes | Call status ID from master |
| `description` | `string` | No | Remarks / summary of the call |
| `call_type` | `string` | No | `outgoing` or `incoming` |
| `audio_file` | `file` | No | Audio recording file (mp3/wav/m4a) |

---

### 7.9. Notes, Alternate Phone & Events
- `POST /api/v1/leads/add-note`: `{"lead_id": 1065, "notes": "..."}`
- `GET /api/v1/leads/notes/{lead_id}`: Retrieves note history.
- `POST /api/v1/leads/add-alternate-phone`: `{"lead_id": 1065, "alt_phone": "9447123456"}`
- `POST /api/v1/leads/add-event`: `{"lead_id": 1065, "event_name": "Callback", "event_date": "2026-11-24", "event_time": "15:00", "description": "..."}`
- `GET /api/v1/leads/timeline/{lead_id}`: Complete chronological audit history.

---

## 8. WhatsApp Live Chat & Bot Management

Counselors can view customer WhatsApp chats in real-time, reply directly via Meta Cloud API, or handover from the automated chatbot.

### 8.1. Get WhatsApp Chat (Full History & Real-Time Incremental Polling)
- **Endpoint:** `GET /api/v1/leads/chat/{lead_id}` (or `GET /api/v1/leads/chat/{lead_id}?last_id={latest_id}`)
- **Headers:** `Authorization: Bearer <TOKEN>`
- **Query Parameter (Optional for Real-time):**
  - `last_id`: *(int)* Pass the highest message ID currently visible in the app. The API will return **only newly arrived messages** (`id > last_id`), saving bandwidth and database query cost.

#### Response (`200 OK`)
```json
{
  "status": "SUCCESS",
  "statusCode": 0,
  "message": "Chat messages fetched.",
  "data": {
    "lead_id": 435,
    "lead_name": "test user name",
    "phone": "919947924959",
    "latest_message_id": 4663,
    "new_messages_count": 2,
    "messages": [
      {
        "id": 4662,
        "message": "Hi, how can I help you?",
        "sender": "807",
        "sender_type": "agent",
        "sender_name": "Tic",
        "created_at": "2026-11-23 14:16:54"
      },
      {
        "id": 4663,
        "message": "Hello, I want to know course fee details",
        "sender_type": "prospect",
        "sender_name": "test user name",
        "created_at": "2026-11-23 14:24:06"
      }
    ]
  }
}
```

#### Flutter Real-time Implementation Pattern:
```dart
import 'dart:async';
import 'package:flutter/material.dart';

class LeadChatScreen extends StatefulWidget {
  final int leadId;
  const LeadChatScreen({Key? key, required this.leadId}) : super(key: key);

  @override
  State<LeadChatScreen> createState() => _LeadChatScreenState();
}

class _LeadChatScreenState extends State<LeadChatScreen> {
  Timer? _realtimeTimer;
  int _latestMessageId = 0;
  List<dynamic> _chatMessages = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadInitialChat();

    // 🚀 Start real-time polling every 3 seconds while chat screen is open
    _realtimeTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _pollNewMessages();
    });
  }

  @override
  void dispose() {
    // 🛑 Always cancel timer when leaving chat screen to save battery & data
    _realtimeTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  // 1. Load full chat on screen open
  Future<void> _loadInitialChat() async {
    final res = await apiService.get('/api/v1/leads/chat/${widget.leadId}');
    if (res != null && res['status'] == 'SUCCESS') {
      setState(() {
        _chatMessages = res['data']['messages'] ?? [];
        _latestMessageId = res['data']['latest_message_id'] ?? 0;
      });
      _scrollToBottom();
    }
  }

  // 2. Poll only new messages every 3 seconds (lightweight & instant)
  Future<void> _pollNewMessages() async {
    final res = await apiService.get(
      '/api/v1/leads/chat/${widget.leadId}?last_id=$_latestMessageId'
    );
    if (res != null && res['status'] == 'SUCCESS') {
      final List newMsgs = res['data']['messages'] ?? [];
      if (newMsgs.isNotEmpty) {
        setState(() {
          _chatMessages.addAll(newMsgs);
          _latestMessageId = res['data']['latest_message_id'];
        });
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
}
```

---

### 8.2. Send WhatsApp Message
Sends a live WhatsApp message directly to the prospect's WhatsApp phone number using Meta Cloud API.

- **Endpoint:** `POST /api/v1/leads/chat/send`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Request Body
```json
{
  "lead_id": 1065,
  "message": "Hi Sreejith, we have sent the syllabus brochure to your email. Please let us know if you have any questions!"
}
```
*(Sending a counselor message automatically sets `chatbot_state.step = 99` to ensure human handover and prevent bot interruptions).*

---

### 8.3. Toggle Automated Chatbot
Manually enable or disable the automated questionnaire bot for this lead.

- **Endpoint:** `POST /api/v1/leads/chat/toggle-bot`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Request Body
```json
{
  "lead_id": 1065,
  "enabled": false
}
```

---

## 9. Master Data Endpoints

Load dropdown options once during app initialization or cache locally.

### 9.1. Combined Master Data
- **Endpoint:** `GET /api/v1/master/data`
- **Headers:** `Authorization: Bearer <TOKEN>`

#### Response (`200 OK`)
```json
{
  "status": "SUCCESS",
  "statusCode": 0,
  "message": "Master data loaded.",
  "data": {
    "statuses": [
      { "id": 1, "name": "Pending" },
      { "id": 2, "name": "Assigned" },
      { "id": 3, "name": "Call Back / Followup" },
      { "id": 4, "name": "Admitted / Converted" },
      { "id": 5, "name": "Not Interested" }
    ],
    "sources": [
      { "id": 1, "name": "Meta WhatsApp Ads" },
      { "id": 2, "name": "Website Form" },
      { "id": 3, "name": "Referral" },
      { "id": 4, "name": "Walk-in" }
    ],
    "counselors": [ ... ]
  }
}
```

---

## 10. Flutter Implementation Best Practices

1. **Token Persistence:** Use `flutter_secure_storage` to persist the JWT Bearer token on app launch.
2. **HTTP Interceptor:** Implement a custom `Dio` interceptor to automatically attach `Authorization: Bearer <token>` and handle `401 Unauthorized` responses by redirecting to `/login`.
3. **Location Permission:** Request `Permission.locationWhenInUse` before triggering `/attendance/punch-in` and `/attendance/punch-out`.
4. **Present Counselors Validation:** When opening the lead assignment modal, always query `/manager/counselors/present` to display only present counselors.
5. **Real-time Chat Polling:** Poll `/leads/chat/{id}` every 3–5 seconds while the chat screen is active, and pause when backgrounded.
