# CampusConnect: Smart Campus Collaboration Platform — Thesis Presentation

---

## ✨ PART 1: GAMMA.APP PROMPT
*Go to [gamma.app](https://gamma.app) → New → Paste this prompt → Generate*

---

```
Create a professional and visually stunning 10-slide academic thesis presentation for a mobile app called "CampusConnect: Smart Campus Collaboration Platform". 

Design theme: Teal and dark blue/cyan color palette, modern tech aesthetic, clean typography, subtle gradients and card-style layouts. Use icons where appropriate.

Slides:

---

SLIDE 1 — Project Title
Title: CampusConnect
Subtitle: Smart Campus Collaboration Platform
Program: BSc in Computer Science
Team Members: [Member 1 Name], [Member 2 Name], [Member 3 Name]
Supervisor: [Supervisor Full Name, Designation]
Add a clean, professional layout with the university crest placeholder area.

---

SLIDE 2 — Project Outline
Title: Presentation Outline
List the following sections in order as a clean numbered or icon-based roadmap:
1. Team Overview
2. Project Overview & Goals
3. Functional Requirements
4. Non-Functional Requirements
5. Technical Diagrams
6. Project Demonstration
7. Discussion & Conclusion

---

SLIDE 3 — Team Overview
Title: Meet the Team
Show 3 team member cards side by side, each with:
- Name placeholder
- Role placeholder (e.g. Lead Developer, UI/UX Designer, Backend Developer)
- Key contributions (e.g. "Developed Flutter UI, integrated Supabase authentication, implemented task management module")
Style: Clean card layout with teal accents.

---

SLIDE 4 — Project Overview & Goals
Title: Project Overview & Goals
Content:
Background & Motivation: Many students experience idle time on campus due to class cancellations or schedule gaps. At the same time, teachers often require student assistance for research work, event organization, academic tasks, or departmental activities. Currently, such opportunities are shared through unstructured platforms like Facebook or WhatsApp, causing students to miss opportunities due to unclear communication and lack of centralized coordination.
Problem Statement: There is no structured, professional system that connects teachers with available students based on skills and real-time campus availability.
Our Solution: CampusConnect is a mobile application built with Flutter and Supabase that creates a centralized, organized, and professional campus collaboration system — improving student engagement and time utilization.
Main Objectives:
- Enable teachers to post tasks and manage student applicants by skill
- Allow students to discover, apply for, and track campus tasks
- Provide an admin dashboard for platform governance and user management
- Support in-app notifications and structured deadline tracking
- Facilitate a transparent rating system for student performance

---

SLIDE 5 — Functional Requirements
Title: Functional Requirements
Content:
List these as clean bullet points or a two-column layout:
- User registration and login (Student, Teacher, Admin roles)
- Teacher: Create, edit, close, and manage tasks
- Student: Browse tasks, apply, track application status
- Admin: Approve/reject teachers, manage all users
- Applicants Queue: View all and accepted applicants
- Rating System: Teachers can rate accepted students
- Deadline Management: Date and time-based task deadlines
- Notifications: In-app deadline reminders and alerts
- Profile Management: Upload profile photo and CV
- Settings: Dark mode, account management

Add a placeholder box labelled: [Use Case Diagram — Insert Here]

---

SLIDE 6 — Non-Functional Requirements
Title: Non-Functional Requirements & Tech Stack
Content:
Non-Functional Requirements:
- Performance: Fast data loading with Supabase real-time queries
- Security: Supabase Row Level Security (RLS) and Auth
- Usability: Intuitive UI with dark/light mode support
- Scalability: Cloud-based Supabase backend supports growth
- Compatibility: Android (Flutter cross-platform)

Tech Stack & Tools:
- Framework: Flutter (Dart)
- Backend & Database: Supabase (PostgreSQL)
- Authentication: Supabase Auth
- Storage: Supabase Storage (profile images, CVs)
- IDE: Android Studio / VS Code
- Version Control: Git
- Design: Material Design 3

---

SLIDE 7 — Technical Diagrams
Title: Technical Diagrams
Layout: Three placeholder boxes side by side with labels:
- [ER Diagram — Insert Here]
- [DFD Diagram — Insert Here]
- [Class Diagram — Insert Here]
Add a short caption below each.

---

SLIDE 8 — Project Demonstration
Title: Project Demonstration
Content:
- Add a large centered placeholder box labelled: [Insert 1-Minute Demo Video or Screenshot Slideshow Here]
- Below: Key features highlighted — Login & Role Selection, Task Management, Application Workflow, Rating System, Admin Dashboard, Notifications
Style: Clean showcase layout with feature icons.

---

SLIDE 9 — Discussion & Conclusion
Title: Discussion, Limitations & Future Scope
Content:
What We Achieved:
- Fully functional mobile application with 3-role access system
- Real-time task management and application tracking
- Secure authentication and cloud-based data storage
- In-app notification system for deadlines and reminders

Limitations:
- No real-time push notifications (in-app only)
- Admin cannot fully delete users from authentication system without backend service
- Designed for Android only currently

Future Scope:
- Firebase Cloud Messaging (FCM) for push notifications
- iOS support
- AI-powered task recommendations for students
- Integration with university LMS systems

---

SLIDE 10 — Thank You / Q&A
Title: Thank You
Subtitle: Questions & Answers
Add team member names again.
Clean, minimal design with teal gradient background.

---

Design notes:
- Use teal (#136781) and dark navy (#0A3C50) as primary colors
- White and light grey for text areas
- Rounded card containers, subtle drop shadows
- Modern sans-serif font (Inter or Poppins)
- Add subtle background pattern or gradient — professional, not distracting
```

---

## ✨ PART 2: FULL SLIDE-BY-SLIDE CONTENT
*Use this to fill in or edit your slides manually*

---

### Slide 1 — Project Title

| Field | Content |
|---|---|
| App Name | CampusConnect |
| Subtitle | Smart Campus Collaboration Platform |
| Program | BSc in Computer Science |
| Team Members | [Name 1] · [Name 2] · [Name 3] |
| Supervisor | [Full Name], [Designation e.g. Associate Professor, Dept. of CS] |

---

### Slide 2 — Project Outline

**Presentation Roadmap:**
1. Team Overview
2. Project Overview & Goals
3. Functional Requirements
4. Non-Functional Requirements
5. Technical Diagrams
6. Project Demonstration
7. Discussion & Conclusion

---

### Slide 3 — Team Overview

| Member | Role | Key Contributions |
|---|---|---|
| [Name 1] | [e.g. Lead Developer] | [e.g. Flutter UI development, navigation, task management module] |
| [Name 2] | [e.g. Backend Developer] | [e.g. Supabase integration, authentication, database design] |
| [Name 3] | [e.g. UI/UX & Testing] | [e.g. UI design, testing, documentation, admin module] |

---

### Slide 4 — Project Overview & Goals

**Background & Motivation:**
Many students experience idle time on campus due to class cancellations or schedule gaps. At the same time, teachers often require student assistance for research work, event organization, academic tasks, or departmental activities. Currently, such opportunities are shared through social media platforms like Facebook or WhatsApp, which are unstructured and inefficient. Many students miss opportunities due to unclear communication, hesitation, or lack of centralized coordination.

**Problem Statement:**
There is no structured, professional system that connects teachers with available students based on skills and real-time campus availability.

**Our Solution:**
CampusConnect is a Flutter-based mobile application backed by Supabase that creates a centralized, organized, and professional campus collaboration system — improving student engagement and time utilization by connecting teachers and students through a structured, role-based task management platform.

**Main Objectives:**
- Enable teachers to post, manage, and close tasks targeting students by skill
- Allow students to discover and apply for relevant campus tasks
- Provide a secure admin dashboard for platform governance and user management
- Support in-app notifications and structured deadline tracking
- Facilitate a transparent teacher-to-student rating system after task completion

---

### Slide 5 — Functional Requirements

**Core Features:**
- Multi-role user registration and login (Student / Teacher / Admin)
- Teachers: Create, edit, and close tasks with deadlines
- Students: Browse tasks, apply, and track application status
- Admin: Approve/reject teacher accounts, manage all users
- Applicants Queue: All applicants + Accepted applicants tabs
- Rating System: Teachers rate students on the accepted tab
- Date + Time deadlines with optional time selection
- In-app notification system for deadline alerts and reminders
- Profile management: photo upload, bio, skills, CV upload
- Dark mode and light mode support in Settings

> 📌 *[Insert Use Case Diagram here]*

---

### Slide 6 — Non-Functional Requirements & Tech Stack

**Non-Functional Requirements:**
- **Performance:** Real-time queries via Supabase PostgreSQL
- **Security:** Supabase Auth + Row Level Security (RLS)
- **Usability:** Intuitive, role-based UI with dark/light mode
- **Scalability:** Cloud-hosted, scales with user growth
- **Compatibility:** Android (Flutter cross-platform framework)

**Technology Stack:**

| Layer | Technology |
|---|---|
| Frontend | Flutter (Dart) |
| Backend | Supabase (PostgreSQL) |
| Authentication | Supabase Auth |
| File Storage | Supabase Storage |
| IDE | Android Studio / VS Code |
| Version Control | Git |
| UI Framework | Material Design 3 |

---

### Slide 7 — Technical Diagrams

> 📌 *[Insert ER Diagram here]*

> 📌 *[Insert DFD Diagram here]*

> 📌 *[Insert Class Diagram here]*

---

### Slide 8 — Project Demonstration

> 🎥 *[Insert 1-minute demo video or screenshot slideshow here]*

**Key Features Shown:**
- Login & Role-based Navigation
- Task Creation and Management (Teacher)
- Task Browsing and Application (Student)
- Applicants Queue with Rating System
- Admin Dashboard and User Management
- In-app Notifications

---

### Slide 9 — Discussion & Conclusion

**What We Achieved:**
- Fully functional 3-role mobile application (Student, Teacher, Admin)
- Structured task lifecycle: Create → Apply → Accept → Rate
- Secure cloud-based authentication and data storage
- In-app deadline notification system
- Profile and CV management with Supabase Storage

**Limitations:**
- No push notifications — notifications are in-app only; users must open the app to see them
- No offline support — the app requires a constant internet connection to function
- Students cannot submit deliverables through the app — no file or document submission system
- Single-institution design — not yet scalable across multiple universities or campuses

**Future Scope:**
- Firebase Cloud Messaging (FCM) for real-time push notifications to device
- iOS support — Flutter's cross-platform capability allows future deployment on iPhones
- AI-powered task recommendations — suggest relevant tasks to students based on their skills and history
- University LMS integration — connect with systems like Moodle or Google Classroom so tasks sync with official course platforms
- Digital certificates — students receive a certificate of completion after successfully finishing a task, verifiable through the platform

---

### Slide 10 — Thank You / Q&A

**Thank You for Your Attention**

*Questions & Answers*

Team: [Name 1] · [Name 2] · [Name 3]
Supervised by: [Supervisor Name, Designation]

---

## 📝 NOTES FOR YOU

- **Diagrams (Slides 5, 7):** Add them once your friend finishes. Just insert the image into the slide.
- **Demo Video (Slide 8):** You can record your screen on the Android emulator using Android Studio's built-in screen recorder.
- **Team names & supervisor:** Fill in the `[placeholders]` with real names.
- **Contributions (Slide 3):** Be specific — evaluators look for clear division of work.
