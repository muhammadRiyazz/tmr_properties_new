# TMR Properties - Real Estate CRM Flutter Mobile Application

TMR Properties CRM is a Flutter mobile application built for real estate teams and property counselors. It empowers both **Counselor Managers** and **Counselors** to manage property leads, monitor attendance, log call interactions, send live WhatsApp messages via Meta Cloud API, schedule site visits, and monitor conversion metrics.

---

## 🚀 Key Features

- **Role-Based Workflows**:
  - **Counselor Manager (`user_under: 1912`)**: Monitor team attendance, assign/reassign leads to active counselors, and review aggregate metrics.
  - **Counselor (`user_under: 510`)**: Daily GPS punch in/out, lead pipeline management, telephonic call logging with audio recording, WhatsApp live chat with chatbot handover, and event scheduling.
- **Attendance Enforcement**: Automatic verification ensuring leads can only be assigned to counselors who are punched in and present today.
- **Meta Cloud API WhatsApp Chat**: Real-time two-way WhatsApp communication with human handover (setting chatbot step to `99`).
- **Comprehensive Analytics**: Visual pipeline status breakdown, follow-ups today, recent leads, and conversion tracking.

---

## 📖 API Documentation

Complete REST API specification and developer integration guide can be found in:
👉 **[API_DOCUMENTATION.md](file:///Users/mymac/Documents/projects/TIC/tmr_properties_new/API_DOCUMENTATION.md)**

### Quick Reference

- **Base URL**: `https://tictechnologies.in/stage/tmrrealestate/api/v1`
- **Data Format**: `application/json (UTF-8)`
- **Auth Header**: `Authorization: Bearer <TOKEN>`

---

## 🛠️ Getting Started

### Prerequisites

- Flutter SDK (v3.12.2 or higher)
- Android Studio / Xcode for device simulation
- Dart SDK

### Installation

1. Clone the repository:
   ```bash
   git clone <repo-url>
   cd tmr_properties_new
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

---

## 📁 Project Structure

```
lib/
├── core/
│   ├── constants/       # App themes, colors, and API route constants
│   ├── network/         # Dio client, response envelopes, interceptors, exceptions
│   ├── services/        # Local storage (token & session persistence)
│   └── utils/           # Formatters, helpers, validators
├── models/              # Strongly-typed data models matching API specifications
│   ├── attendance_model.dart
│   ├── chat_model.dart
│   ├── counselor_model.dart
│   ├── dashboard_model.dart
│   ├── lead_model.dart
│   ├── master_data_model.dart
│   └── user_model.dart
├── providers/           # State management with Provider
├── services/            # ApiService implementation covering all endpoints
└── views/               # Responsive Flutter screens (Auth, Dashboard, Leads, Chat, Attendance)
```
