# Implementation Plan: Dark Mode Adaptations, Teacher Contact Details, and Admin Welcome Name

This plan outlines changes to implement the requested modifications inside `C:\Users\ASUS\.gemini\antigravity\scratch\campcon\CampusConnect\campus_connect`.

---

## User Review Required

> [!IMPORTANT]
> **Supabase Database Columns Required:**
> To save the teacher's contact details, you need to run the following SQL command in your Supabase SQL Editor.
> If you don't run it right away, the app will still work safely (it will catch the error and fallback to light updates), but contact details won't be saved to the database.
> ```sql
> ALTER TABLE teachers ADD COLUMN IF NOT EXISTS contact_email text;
> ALTER TABLE teachers ADD COLUMN IF NOT EXISTS contact_number text;
> ```

---

## Proposed Changes

### 1. Admin Welcome Name & Backgrounds

#### [MODIFY] [admin_homepage.dart](file:///C:/Users/ASUS/.gemini/antigravity/scratch/campcon/CampusConnect/campus_connect/lib/Admin/admin_homepage.dart)
- Fetch the logged-in admin's actual name from the `profiles` table inside `_loadMetrics()`.
- Replace the hardcoded `'Welcome, Admin 🛡️'` with the loaded name.
- Remove `backgroundColor: Colors.grey[50]` from the `Scaffold` widget so it inherits the correct theme color in dark mode.

#### [MODIFY] [manage_user_page.dart](file:///C:/Users/ASUS/.gemini/antigravity/scratch/campcon/CampusConnect/campus_connect/lib/Admin/manage_user_page.dart)
- Remove `backgroundColor: Colors.grey[50]` from the `Scaffold`.
- Update the Search Bar container background and TextField background to adapt dynamically when dark mode is ON.

#### [MODIFY] [teacher_approve_page.dart](file:///C:/Users/ASUS/.gemini/antigravity/scratch/campcon/CampusConnect/campus_connect/lib/Admin/teacher_approve_page.dart)
- Remove `backgroundColor: Colors.grey[50]` from the `Scaffold`.

---

### 2. Teacher Profile Contact Details

#### [MODIFY] [t_profile_page.dart](file:///C:/Users/ASUS/.gemini/antigravity/scratch/campcon/CampusConnect/campus_connect/lib/Teacher/t_profile_page.dart)
- Display **Contact Email** and **Contact Number** fields in the Faculty Details card.
- Add text fields for "Contact Email" and "Contact Number" in the profile edit dialog (`_showEditProfileDialog`).
- Update database write: try writing both fields to the `teachers` table. If it fails (due to columns not yet created in Supabase), catch the error, write the other fields as a fallback, and display a warning banner.

---

### 3. Student Task Details Contact Details

#### [MODIFY] [taskdetails_page.dart](file:///C:/Users/ASUS/.gemini/antigravity/scratch/campcon/CampusConnect/campus_connect/lib/Student/taskdetails_page.dart)
- Read `contact_email` and `contact_number` from the loaded `_teacherData`.
- Display them clearly with icons (email and phone) below the teacher's designation and office room.

---

## Verification Plan

### Automated Tests
- Run `flutter analyze` inside the `campus_connect` folder to ensure compile-time safety and zero syntax errors.

### Manual Verification
- Log in as Admin and verify that your name is displayed dynamically in the welcome banner and that the pages turn dark/light correctly.
- Log in as Teacher, edit profile info to add your contact details, and save.
- Log in as Student, select a task, and verify that the teacher's email and contact number are visible on the Task Details page.
