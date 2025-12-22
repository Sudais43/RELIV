# 🏥 Reliv — AI Health Companion
## Comprehensive Feature Report
**Generated:** December 22, 2025  
**App Version:** MVP (Minimum Viable Product)

---

## 📱 **App Overview**
Reliv is a comprehensive health tracking and management application with AI-powered insights. Built with Flutter, it features a modern ocean-themed UI (Ascenity + Teal color system) with full light/dark mode support.

---

## 🗂️ **Navigation Structure**

### Bottom Navigation (5 Tabs)
1. **Home** — Dashboard with health overview
2. **Logs** — Medication, nutrition, and workout tracking
3. **Insights** — Analytics and AI-driven health patterns
4. **AI** — Chat interface with health companion
5. **Settings** — Profile, preferences, and data management

---

## ✨ **Core Features**

### 🏠 **1. Home Dashboard**
**Location:** `features/home/screens/dashboard_screen.dart`

#### Displayed Elements:
- **Personalized Greeting** — Time-based greeting with user's name
- **Daily Streaks Card** — Track consecutive days of health activities
- **Health Summary Cards:**
  - Medication adherence
  - Calorie balance (consumed vs burned)
  - Activity minutes
  - Water intake
- **Quick Action Buttons:**
  - Log meal
  - Add medication
  - Log activity
  - Scan prescription (OCR)
- **Today's Medications** — Upcoming medication reminders
- **Recent Activity Feed** — Latest health logs

#### Data Integration:
- Pulls from Hive local database
- Real-time updates with `ValueListenableBuilder`
- Calculates daily totals and streaks

---

### 📝 **2. Logs System**
**Location:** `features/logs/screens/logs_screen.dart`

#### 2.1 Medications Tab
**Location:** `features/logs/tabs/meds_tab.dart`

**Features:**
- **Prescription Management**
  - Add prescriptions via form or OCR scan
  - Medication name, dosage, time
  - Prescriber information
  - Start date and refills tracking
  - Special instructions
- **Medication Cards** — Display with:
  - Drug name and dosage
  - Next dose time
  - Prescriber name
  - Refill status
- **Reminder Setup** — Schedule notifications for doses
- **Quick Add Button** — Blue circular FAB

**Mock Data Shown:**
- Amoxicillin 500mg @ 08:00 (Dr. Emily Chen)
- Lisinopril 10mg @ 09:00 (Dr. Mark Smith)
- Atorvastatin 20mg @ 20:00 (Dr. Sarah Johnson)

#### 2.2 Nutrition Tab
**Location:** `features/logs/tabs/nutrition_tab.dart`

**Features:**
- **Today's Meals View**
  - Add meals with macro tracking
  - Calorie, protein, carbs, fat logging
  - Meal timestamp
  - Quick meal search
- **Macro Summary Card** — Daily totals:
  - Total calories
  - Protein, carbs, fat breakdown
  - Visual progress bars
- **Water Intake Widget** — Track hydration (glasses/day)
- **Meal Plans Section**
  - Pre-built meal plans:
    - **Heart Healthy** — 1800-2000 cal (Cardio)
    - **Keto Friendly** — 1500-1800 cal (Weight Loss)
    - **High Protein** — 2200-2500 cal (Muscle)
    - **Mediterranean** — 2000 cal (Balanced)
  - Each plan shows:
    - Title, description, tag
    - Calorie range
    - Sample meals (e.g., Daal Chawal, Chicken Biryani)
    - Themed icon and color
- **Add Meal Sheet** — Bottom sheet modal with form
- **Create Custom Meal Plans** — Dialog form

#### 2.3 Workout Tab
**Location:** `features/logs/tabs/workout_tab.dart`

**Features:**
- **Two Views:**
  - Today's Workout Log
  - Workout Plans
- **Workout Plans** (Pre-seeded):
  - Full Body Strength
  - Cardio Blast
  - Yoga & Flexibility
  - HIIT Circuit
- **Workout Cards** — Display:
  - Title, duration, difficulty
  - Exercise count
  - Target muscle groups
- **Active Workout Screen** — Start workout with timer
- **Create Workout** — Custom workout builder
- **Add Exercise Sheet** — Log individual exercises
- **Workout History** — Track completed workouts

---

### 📊 **3. Analytics / Insights**
**Location:** `features/analytics/screens/analytics_screen.dart`

#### Displayed Analytics:
- **Health Score Card** — AI-generated overall health score
- **Calorie Balance Chart** — Bar chart showing:
  - Daily calorie intake (food)
  - Daily calorie burn (activity)
  - Net balance
- **Activity Trends** — Line chart tracking activity over time
- **Macro Distribution** — Pie chart for protein/carbs/fat
- **Weekly Summary** — 7-day health overview

#### AI-Driven Insights:
- Pattern recognition in health logs
- Recommendations based on data
- Trend analysis

---

### 🤖 **4. AI Chat Interface**
**Location:** `features/ai/screens/ai_chat_screen.dart`

#### Design (WhatsApp-Inspired):
- **Ocean-Themed Aesthetic**
  - User messages: Right-aligned, Honolulu Blue (light) / Teal Shimmer (dark)
  - AI messages: Left-aligned, Snow/surface (light) / Navy Teal (dark)
  - Robin Cyan accent border on AI messages
- **Chat Bubbles:**
  - Max 75% screen width
  - Rounded corners (18px)
  - Slightly sharper top-right corner on user messages (4px)
  - NO avatars — clean minimal design
- **Floating Pill Input Bar:**
  - Fully rounded (28px radius)
  - Light mode: Snow White with Honolulu Blue border
  - Dark mode: Navy Teal with Teal Breeze border
  - Circular send button with upward arrow
  - Multiline text support
- **Animations:**
  - Fade + slide up (20px) for new messages
  - Smooth auto-scroll to bottom
  - Haptic feedback on send
- **Typing Indicator:**
  - Three animated teal/cyan dots
  - Staggered pulsing effect (600ms)
  - Robin Cyan accent border

#### AI Capabilities:
- Health question answering
- Medication interaction checks
- Meal advice based on logs
- Contextual health insights
- Mock responses (simulated 2s delay)

**Sample Responses:**
- "It's important to take your medications at the same time every day..."
- "Your protein intake is slightly low today..."
- "Based on your recent health logs, I recommend focusing on consistent sleep patterns..."

---

### ⚙️ **5. Settings**
**Location:** `features/settings/screens/settings_screen.dart`

#### Available Options:
- **Profile Section:**
  - View/edit profile
  - Profile picture
  - Basic info (name, age, gender)
- **Preferences:**
  - Notification toggles
  - Theme selection (light/dark/system)
  - Language (if applicable)
- **Data Management:**
  - Clear all data (medications, logs, activities)
  - Confirmation dialogs for safety
- **Account:**
  - Sign out with confirmation
  - Delete account option
- **About:**
  - App version
  - Terms of service
  - Privacy policy

---

## 🔐 **Authentication System**
**Location:** `features/auth/`

### Screens:
1. **Enhanced Login Screen** — Email/password login with ocean theme
2. **Enhanced Register Screen** — New account creation
3. **Forgot Password Screen** — Password reset flow
4. **Reset Password Screen** — New password input

### Features:
- **Supabase Integration** — Backend authentication
- **Auth Service** — Centralized auth logic
- **Error Handling** — User-friendly error messages
- **Validators** — Email/password validation
- **Session Management** — Persistent login state

---

## 🎯 **Onboarding Experience**
**Location:** `features/onboarding/screens/onboarding_screen.dart`

### Flow:
1. Welcome screen with app introduction
2. Feature highlights
3. Permission requests (notifications)
4. Profile setup wizard

### After Onboarding:
- **Profile Setup Screen** — First-time profile creation
  - Name, age, gender
  - Health goals
  - Initial preferences
- Marked as complete in Hive settings
- Direct to main app

---

## 📸 **OCR Prescription Scanner**
**Location:** `features/ocr/screens/camera_screen.dart`

### Capabilities:
- **Camera Integration** — Native camera access
- **Google ML Kit** — Text recognition
- **Prescription Scanning:**
  - Extract medication names
  - Detect dosage information
  - Capture prescriber details
- **Post-Processing:**
  - Show extracted text in modal
  - Edit before saving
  - Auto-populate medication form
- **Error Handling:**
  - No text detected warnings
  - Permission denial handling
  - Camera access issues

---

## 👤 **Profile Management**
**Location:** `features/profile/`

### Screens:
1. **Profile Setup Screen** — Initial profile creation (required)
2. **Edit Profile Screen** — Modify existing profile

### Data Stored (Hive):
- Name
- Age
- Gender
- Health goals
- Activity level
- Dietary preferences
- Medical conditions

---

## 🎨 **Design System**

### Theme:
- **Ocean Depth Color Palette** (Ascenity + Teal)
  - Honolulu Blue (#027BCE) — Primary
  - Robin Cyan (#1CCAD8) — Accent
  - Teal Breeze (#14B8A6) — Differentiation
  - Teal Shimmer (#2DD4BF) — Light teal
  - Oxford Navy (#0A2239) — Dark background
  - Snow White (#FFFAFA) — Light background
  - Navy Teal (#0C3B4A) — Dark surfaces

### Components:
- **No Shadows** — Completely flat design per user request
- **Glass Card** — Translucent container widget
- **Smooth Animations** — 400ms easing with animate_do
- **Material 3** — Modern Flutter design language
- **Google Fonts** — Custom typography

---

## 💾 **Data Management**

### Local Storage (Hive):
- **Typed Boxes:**
  - `medications` — Medication models
  - `food_logs` — FoodLog models
  - `activity_logs` — ActivityLog models
  - `workout_plans` — WorkoutPlan models
  - `meal_plans` — MealPlan models
  - `workout_logs` — WorkoutLog models
  - `user_profile` — UserProfile model
  - `settings` — App preferences

### Backend (Supabase):
- Authentication
- User data sync (future)
- Cloud backup (future)

---

## 🔔 **Notifications**
**Location:** `core/services/notification_service.dart`

### Capabilities:
- **Medication Reminders** — Scheduled notifications for doses
- **Permission Handling** — Request and check notification permissions
- **Local Notifications** — Flutter local notifications plugin
- **Custom Sounds** — Themed notification sounds (optional)

---

## 📦 **Sample Data**
**Location:** `sample_data/`

### Pre-loaded Data:
1. **exercises.json** — Sample workout exercises
2. **meals.json** — Common Pakistani/international meals
3. **medicines.json** — Common medications database

---

## 🔧 **Core Services**

### 1. API Service
**Location:** `core/services/api_service.dart`
- External API integrations
- HTTP request handling

### 2. Data Reference Service
**Location:** `core/services/data_reference_service.dart`
- Sample data loading
- Reference data management

### 3. Local DB
**Location:** `core/services/local_db.dart`
- Hive database operations
- CRUD helpers

### 4. Local Storage
**Location:** `core/services/local_storage.dart`
- Shared preferences
- Key-value storage

### 5. Supabase Service
**Location:** `core/services/supabase_service.dart`
- Supabase client wrapper
- Database queries
- Auth helpers

---

## 📱 **App Flow Summary**

```
Launch App
    ↓
Auth Gate (checks session)
    ↓
┌─────────────────┬──────────────────┐
│                 │                  │
No Session     Has Session      Password Recovery
    ↓               ↓                  ↓
Onboarding?    Profile?        Reset Password
    ↓               ↓
Login Screen   Profile Setup
    ↓               ↓
Register       Main Scaffold
    ↓               ↓
Profile Setup  ┌───────────────────┐
    ↓          │ 5-Tab Navigation  │
Main App   ────┤   1. Home         │
               │   2. Logs         │
               │   3. Insights     │
               │   4. AI Chat      │
               │   5. Settings     │
               └───────────────────┘
```

---

## 🚀 **Key Technologies**

### Flutter Packages:
- `hive_flutter` — Local database
- `supabase_flutter` — Backend & auth
- `animate_do` — Smooth animations
- `fl_chart` — Charts and graphs
- `google_mlkit_text_recognition` — OCR
- `image_picker` — Camera/gallery
- `google_fonts` — Typography
- `intl` — Date formatting
- `uuid` — Unique IDs

---

## 📈 **Feature Status**

### ✅ Fully Implemented:
- Authentication (login, register, password reset)
- Home dashboard with health overview
- Medication logging and reminders
- Nutrition tracking with macro calculations
- Workout plans and logging
- AI chat interface (UI complete, mock responses)
- Analytics charts and insights
- Settings and profile management
- OCR prescription scanning
- Onboarding flow
- Theme system (light/dark modes)

### 🚧 Partial/Mock Data:
- AI responses (currently mock/simulated)
- Sample medications, meals, workouts pre-loaded
- Analytics use local data (no cloud sync yet)

### 📝 Future Enhancements (Not Yet Implemented):
- Real AI integration (OpenAI/Anthropic API)
- Cloud data sync across devices
- Wearable device integration
- Barcode scanning for food items
- Social features (share progress)
- Doctor/pharmacy integrations
- Advanced analytics with ML predictions

---

## 🎯 **Current User Journey**

1. **First Launch:**
   - See onboarding screens
   - Create account or log in
   - Complete profile setup
   - Grant notification permissions

2. **Daily Use:**
   - Open app → see dashboard with today's overview
   - Log medications via Logs tab
   - Add meals and track macros
   - Start workout from workout plans
   - Check insights for health patterns
   - Chat with AI for health questions
   - Review and adjust in settings

3. **Key Interactions:**
   - Quick actions from dashboard
   - OCR scan prescription (camera)
   - Bottom sheet modals for adding data
   - Real-time updates via Hive listeners
   - Smooth tab navigation
   - Haptic feedback on actions

---

## 💡 **Design Philosophy**

### UI/UX Principles:
- **Minimal & Clean** — No shadows, flat design
- **Ocean-Themed** — Cool, calming color palette
- **Accessible** — High contrast, readable text
- **Consistent** — Unified design language
- **Responsive** — Adapts to light/dark modes
- **Delightful** — Smooth animations, haptic feedback

### User-Centric:
- **Quick Actions** — Fast access to common tasks
- **Clear Hierarchy** — Important info prominent
- **Forgiving** — Confirmation dialogs for destructive actions
- **Informative** — Helpful hints and instructions
- **WhatsApp-Inspired Chat** — Familiar, intuitive AI interface

---

## 📊 **App Statistics**

- **Total Features:** 9 major feature areas
- **Screens:** 30+ unique screens
- **Data Models:** 8+ Hive-backed models
- **Navigation Tabs:** 5 main tabs
- **Color Palette:** 12 semantic colors
- **Animations:** Fade, slide, scale transitions
- **Supported Platforms:** iOS, Android, Web (Flutter)

---

## 🔒 **Privacy & Security**

- **Local-First:** Primary data stored on device (Hive)
- **Encrypted Auth:** Supabase handles secure authentication
- **No Tracking:** No third-party analytics (currently)
- **User Control:** Clear data option in settings
- **HIPAA Considerations:** Health data handled responsibly

---

## 📱 **Installation & Setup**

1. Clone repository
2. Install Flutter SDK (3.x+)
3. Run `flutter pub get`
4. Configure Supabase credentials
5. Run `flutter run`

**Required Permissions:**
- Camera (for OCR scanning)
- Notifications (for medication reminders)
- Storage (for local database)

---

## 🎨 **Branding**

**App Name:** Reliv  
**Tagline:** AI Health Companion  
**Primary Color:** Honolulu Blue (#027BCE)  
**Design Language:** Ocean Depth (Ascenity + Teal)  
**Typography:** Google Fonts (via Material 3)  

---

## 📝 **Notes**

- App is in MVP stage with core features functional
- AI chat uses mock responses (real AI integration pending)
- Sample data pre-loaded for demo purposes
- No cloud sync yet (all data local)
- Perfect light/dark mode support throughout

---

**End of Report**  
Generated by GitHub Copilot for Reliv MVP  
Last Updated: December 22, 2025
