# 🚀 QUICK START: System Diagnostics

## How to Run Diagnostics (3 Methods)

### Method 1: UI Button (Easiest) ⭐
1. Open your app
2. Tap **Settings** (bottom navigation)
3. Scroll down to **"System Diagnostics"** (orange DEBUG badge)
4. Tap **"Run Full Diagnostics"**
5. Open VS Code Debug Console: `View → Debug Console` or `Ctrl+Shift+Y`
6. See the full report

### Method 2: Quick Health Check
1. Go to **Settings → System Diagnostics**
2. Tap **"Quick Health Check"**
3. See ✅ or ❌ result immediately

### Method 3: Code Integration
```dart
import 'package:reliv/core/shared/utils/system_diagnostics.dart';

// In any button or initState:
await SystemDiagnostics.run();
```

---

## What Gets Checked ✅

### Hive Database
- ✅ Medications count + sample data
- ✅ Moods count + latest entry
- ✅ Food logs count + latest entry  
- ✅ Activity logs count + latest entry
- ✅ User profile data (name, age, height, weight)
- ✅ Settings (onboarding status)

### Authentication
- ✅ User ID
- ✅ Email address
- ✅ Session status
- ✅ Email confirmation status
- ✅ Last sign-in time

### Notifications
- ✅ Pending notification count
- ✅ List of scheduled reminders
- ✅ Notification details (title, body)

### Data Consistency
- ✅ Medications match notifications (ID verification)
- ✅ Orphaned notifications detection
- ✅ Missing notification detection

---

## Critical Tests to Run

### 1. Offline Persistence Test
```
1. Turn OFF WiFi
2. Add medication
3. Force close app
4. Reopen app
5. Run diagnostics

✅ PASS: Medication count increased
❌ FAIL: Medication count is 0
```

### 2. Notification Scheduling Test
```
1. Run diagnostics → Note notification count
2. Add medication
3. Run diagnostics again

✅ PASS: Notification count increased by 1
❌ FAIL: Count didn't change
```

### 3. Auth Persistence Test
```
1. Login
2. Run diagnostics → Note user ID
3. Force close app
4. Reopen app
5. Run diagnostics again

✅ PASS: Same user ID, still authenticated
❌ FAIL: Shows "NOT AUTHENTICATED"
```

---

## Interpreting Results

### ✅ Healthy System
```
💊 Medications Box: 3 items
😊 Moods Box: 5 items
🍎 Food Logs Box: 12 items
🏃 Activity Logs Box: 8 items
👤 User Profile Box: 1 items

✅ AUTHENTICATED
   User ID: abc123...
   
Pending Notifications: 3
✅ All medications have scheduled notifications
✅ All notifications have corresponding medications
```

### ❌ Unhealthy System
```
❌ CRITICAL: Hive boxes not opened!
```
**Fix**: Check `main.dart` → verify `Hive.openBox()` calls

```
💊 Medications Box: 0 items (after adding meds)
```
**Fix**: Adapter not registered OR typeId conflict

```
⚠️ Medications WITHOUT notifications:
   - Panadol (ID: 0)
```
**Fix**: `scheduleNotification()` not called on save

```
❌ NOT AUTHENTICATED (but you are logged in)
```
**Fix**: Supabase initialization issue

---

## Common Issues & Fixes

### Issue: "Box not found"
**Cause**: Box not opened in main()  
**Fix**: Add `await Hive.openBox<YourModel>('box_name')` to main.dart

### Issue: "Cannot read unknown type"
**Cause**: Adapter not registered  
**Fix**: Add `Hive.registerAdapter(YourModelAdapter())` BEFORE opening box

### Issue: Medication count is 0 after restart
**Cause**: Data not persisting  
**Fix**: 
1. Verify adapter typeId is unique
2. Check if box is opened with correct type: `Box<Medication>` not `Box`
3. Ensure `box.add()` is called (not just creating object)

### Issue: Notifications not showing in diagnostics
**Cause**: `scheduleNotification()` not called  
**Fix**: Check `add_medication_screen.dart` → verify notification is scheduled after `box.add()`

---

## Before Production

⚠️ **REMOVE THESE FILES**:
- `lib/core/shared/utils/system_diagnostics.dart`
- `lib/features/settings/presentation/screens/debug_screen.dart`

⚠️ **REMOVE FROM SETTINGS**:
- "System Diagnostics" list tile in `settings_screen.dart`

---

## FYP Defense Tip

When demonstrating your app:

1. **Show the diagnostics screen first**
   - "This diagnostic system validates all data persistence"
   - Run health check → Show ✅ result

2. **Add data live**
   - Add a medication
   - Run diagnostics again
   - Show increased count in console

3. **Restart the app**
   - Force close
   - Reopen
   - Run diagnostics
   - Show data persisted

This proves your app isn't just a UI mockup—it's a fully functional system with real data persistence. 🎓

---

*Quick Reference | December 2025 | For Development Only*
