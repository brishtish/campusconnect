# Walkthrough: Dynamic Welcome Greetings, Adaptable Backgrounds, and Contact Details

This walkthrough details the completed changes inside the `campus_connect` project. All changes have been tested and verified for syntax accuracy.

---

## Changes Implemented

### 1. App-wide Dark Mode Text Color Fix
* **Theme Configuration (`lib/main.dart`):**
  * **The Problem:** The app was using Google Fonts Poppins text theme `GoogleFonts.poppinsTextTheme()`. Because it was called without parameters in both themes, it defaulted to the light text theme (which contains hardcoded black text colors), causing text to remain black (and thus invisible) on dark backgrounds when system dark mode was ON.
  * **The Fix:** Updated `main.dart` to load the appropriate brightness text styles:
    * Light Theme text theme: `GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme)`
    * Dark Theme text theme: `GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme)`
  * All non-hardcoded text throughout the Teacher, Student, and Login panels will now automatically turn white/light grey in dark mode.

### 2. Admin Features (Dashboard & Styling)
* **Dynamic Welcome Greeting (`lib/Admin/admin_homepage.dart`):**
  * Modified the homepage to fetch the logged-in admin's profile name from Supabase `profiles` table.
  * Replaced `'Welcome, Admin 🛡️'` with the loaded name (e.g. `'Welcome, John Doe 🛡️'`).
* **Dark Mode Scaffold background color:**
  * Removed hardcoded `backgroundColor: Colors.grey[50]` from Scaffold widgets in `admin_homepage.dart`, `manage_user_page.dart`, and `teacher_approve_page.dart` so they automatically use the dark mode theme's scaffold background.
  * Updated Search Bar Container and Text Field fill colors in `manage_user_page.dart` to adapt to dark/light themes dynamically.

### 3. Student Panel Styling & Features
* **CV Upload Button styling (`lib/Student/Student_Profile_Page.dart`):**
  * Updated the upload CV button theme colors to be dark mode compliant:
    * Background: `isDark ? Colors.grey[800] : Colors.grey[200]`
    * Text/Icon: `isDark ? Colors.white70 : Colors.black87`
* **Student-facing Task Details (`lib/Student/taskdetails_page.dart`):**
  * Updated the task details page to fetch the posting teacher's email and phone number and display them clearly with email and phone icons.

### 4. Teacher Profile Contact Details
* **Profile details view & edit dialog (`lib/Teacher/t_profile_page.dart`):**
  * Updated profile views to display **Contact Email** and **Contact Number** fields under Faculty Details.
  * Added corresponding text input fields to the **Edit Profile Info** dialog.
  * **Database write fallback:** Wrapped the update command in a try-catch. If the `contact_email` and `contact_number` columns are not yet added to Supabase, the app will update the other fields as a fallback and display a SnackBar warning instead of crashing.

---

## Supabase SQL Migration Instructions

To fully enable the saving of teacher contact details, please copy and run this query inside your **Supabase Console -> SQL Editor**:

```sql
ALTER TABLE teachers ADD COLUMN IF NOT EXISTS contact_email text;
ALTER TABLE teachers ADD COLUMN IF NOT EXISTS contact_number text;
```
*(If you run the app without executing this SQL migration, the app will function normally but warn that contact fields could not be saved to Supabase yet).*
