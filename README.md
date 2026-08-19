# 🩺 CareBridge — AppSprint 2026

<div align="center">

![CareBridge Badge](https://img.shields.io/badge/AppSprint_2026-Healthcare_Edition-0D9488?style=for-the-badge&logo=flutter)
![Flutter](https://img.shields.io/badge/Flutter-3.47.0-02569B?style=for-the-badge&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.13.0-0175C2?style=for-the-badge&logo=dart)
![Tests](https://img.shields.io/badge/Tests-10%2F10_Passed-10B981?style=for-the-badge&logo=checkmarx)
![License](https://img.shields.io/badge/Offline_First-100%25_Private-8B5CF6?style=for-the-badge)

### *"Understand your health. Communicate it better."*

**CareBridge** is an offline-first personal health organization and doctor-communication companion built for **AppSprint 2026**.

</div>

---

## 📌 The Problem

During medical appointments, patients face a common, high-stakes communication challenge:
- **Misremembered Timelines**: *"When did this pain start? Was it Monday or last week?"*
- **Scattered Data**: Vitals, medications, and lab reports are kept in disparate apps, notes, or paper receipts.
- **Forgot Questions**: In the rush of a 10-minute consultation, patients forget critical questions they intended to ask.
- **Fragmented History**: Doctors receive partial, unstructured information, leading to rushed or imprecise assessments.

---

## 💡 The Solution: CareBridge

CareBridge bridges the doctor-patient communication gap by transforming everyday symptom logs, vitals measurements, and active medications into a structured, consultation-ready **Doctor Brief** in seconds.

```mermaid
graph TD
    A[Patient Logs Offline] --> B(Symptoms & Severity 1-10)
    A --> C(Vitals BP/Pulse/SpO2/Temp)
    A --> D(Active Medications & Adherence)
    A --> E(Lab Reports & Records Vault)
    
    B --> F[Doctor Brief Wizard]
    C --> F
    D --> F
    E --> F
    
    F --> G[Clinical Consultation Summary]
    G --> H[1-Tap Copy / WhatsApp / Print / PDF]
    G --> I[Focused, Accurate Doctor Consultation]
```

---

## ✨ Core Features & Differentiators

### 1. 📋 Doctor Brief Generator (*Key Differentiator*)
- **6-Step Clinical Wizard**:
  1. Primary Consultation Concern
  2. Symptom Selection (severity badges, duration, frequency, triggers)
  3. Recent Vitals Summary (systolic/diastolic, heart rate, SpO2, temp)
  4. Active Medications & Known Allergies
  5. Interactive Doctor Questions Checklist (pre-populated clinical queries + custom questions)
  6. Final Review & Export
- **Export & Share**: 1-tap copy to clipboard, shareable WhatsApp/SMS text, and formatted print layout.

### 2. 🧠 Smart Health Organizer (AI-Assisted Natural Language Parsing)
- Transforms unstructured notes (e.g., *"Throbbing headache since Monday, worse with laptop screen, took paracetamol 500mg"*) into structured clinical records offline.
- Identifies symptoms, duration, severity estimate (1–10), triggers, self-reported medication mentions, and suggested doctor questions.
- Built-in **1-Tap Judge Demo Presets** for instant presentation.

### 3. 🚨 Emergency Medical ID & SOS Mode
- High-contrast emergency red styling.
- 1-Tap speed dialer for **CALL 112** (Emergency Assistance — India) and **ICE Emergency Contacts**.
- Prominently displays Blood Group (`O+`), known allergies (`Penicillin`), chronic conditions, and active medications.

### 4. 👨‍👩‍👧 Caregiver & Family Snapshot
- Fast profile switcher between **Aarav (Self, 32y)** and **Sunita (Mom, 58y)**.
- Caregiver view showing vitals history, medication adherence checkboxes, and upcoming visits.
- 1-Tap **Copy & Share Caregiver Snapshot** for family peace of mind.

### 5. ⏱️ Unified Health Timeline & Health Hub
- Chronological health feed integrating symptoms, vitals, meds, documents, and doctor visits.
- Interactive filter chips (**All, Symptoms, Vitals, Meds, Records, Consults**) with real-time search.
- Dedicated modules for Symptoms (severity slider), Vitals (manual tracking), Medication Manager (daily dose checkboxes), Records Vault, and Appointments.

---

## 🛡️ Medical Safety & Ethical AI Guardrails

CareBridge strictly upholds medical ethics and non-diagnostic safety standards:

> [!IMPORTANT]
> **Safety Core Principles**:
> 1. **Zero Medical Diagnoses**: CareBridge never attempts to diagnose illnesses, predict disease certainty, or formulate treatment recommendations.
> 2. **Clear Labeling**: All data is explicitly labeled as **user-provided / self-reported**.
> 3. **Emergency Redirection**: For severe symptoms (8+/10 severity or high-risk keywords), immediate high-contrast emergency dialer (CALL 112 / ICE Contact) prompts are displayed.
> 4. **100% Offline & Private**: Zero external cloud dependency or third-party data tracking. All health data is persisted locally on-device.

---

## ⏱️ 60–90 Second Competition Judging Script

| Time | Action | Presentation Script |
|---|---|---|
| **0:00 - 0:15** | Open Home Screen with Aarav's Demo Profile | *"Good morning judges. Patients often struggle to remember and communicate their health history accurately during short doctor consultations. This is **CareBridge** — Understand your health. Communicate it better."* |
| **0:15 - 0:35** | Tap **Generate Doctor Brief** | *"Our key differentiator is the **Doctor Brief Generator**. In 6 simple steps, it aggregates current symptoms, vitals, medications, and questions into a structured clinical summary ready to share or print before walking into the clinic."* |
| **0:35 - 0:50** | Navigate to **Smart Health Organizer** & tap Preset 1 | *"Patients often describe symptoms in freeform text. Our offline AI parser structures raw notes into symptoms, severity, duration, and doctor questions without sending sensitive data to external clouds."* |
| **0:50 - 1:05** | Tap **Emergency ID** | *"In urgent situations, CareBridge provides a high-contrast Emergency Medical ID with 1-tap SOS dialing and critical allergy details."* |
| **1:05 - 1:20** | Open **Caregiver Snapshot** & switch to Mom | *"CareBridge also empowers families with Caregiver Snapshots to monitor medication adherence and vitals for elderly parents."* |

---

## 📁 Code Architecture

```
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart         # Healthcare Teal, Emerald, Coral/Amber palette
│   │   ├── app_strings.dart        # Medical disclaimers, headers, & notices
│   │   └── app_typography.dart     # Material 3 typography hierarchy
│   ├── theme/
│   │   ├── app_theme.dart          # M3 Light & Dark themes
│   │   └── theme_provider.dart     # Reactive theme notifier
│   └── utils/
│       ├── date_formatter.dart     # Clinical timestamp & relative time formatters
│       └── text_parser.dart        # Deterministic offline NLP organizer
├── data/
│   ├── datasources/
│   │   └── demo_data_source.dart   # Realistic dataset (Aarav & Mom)
│   ├── models/
│   │   ├── user_profile_model.dart
│   │   ├── symptom_model.dart
│   │   ├── vital_model.dart
│   │   ├── medication_model.dart
│   │   ├── health_record_model.dart
│   │   ├── appointment_model.dart
│   │   ├── doctor_brief_model.dart
│   │   └── timeline_event_model.dart
│   └── repositories/
│       └── health_repository.dart  # Central reactive state & CRUD repository
├── shared/widgets/
│   ├── medical_disclaimer_banner.dart
│   ├── empty_state_view.dart
│   ├── safety_warning_dialog.dart
│   └── search_bar_widget.dart
├── features/
│   ├── home/                       # Primary dashboard & Hero Doctor Brief CTA
│   ├── timeline/                   # Chronological health events feed
│   ├── health_hub/                 # Tabbed navigation hub
│   ├── doctor_brief/               # 6-step Wizard, preview, saved briefs
│   ├── symptoms/                   # Symptom tracker & severity slider
│   ├── vitals/                     # Vitals tracker (BP/Pulse/SpO2/Temp)
│   ├── medications/                # Medication manager & daily adherence
│   ├── records/                    # Health records vault
│   ├── appointments/               # Upcoming/past consultations
│   ├── smart_organizer/            # NLP text parser & demo presets
│   ├── emergency/                  # High-contrast SOS & Medical ID
│   ├── caregiver/                  # Family snapshot & switcher
│   ├── profile/                    # Patient info & ICE contacts
│   └── settings/                   # Demo presets, theme mode, & privacy
└── main.dart                       # App entry point & bottom navigation scaffold
```

---

## 🧪 Verification & Test Results

```bash
# Run static analysis
flutter analyze
# Output: No issues found! (0 errors, 0 warnings)

# Run automated test suite
flutter test
# Output: 10/10 tests passed (100% pass rate)
```

---

<div align="center">

**CareBridge** — Built with ❤️ for **AppSprint 2026**

</div>
